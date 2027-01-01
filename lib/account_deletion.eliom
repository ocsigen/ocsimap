open%client Eliom.Content.Html

(* An account has no password until its owner has completed it. *)
type%shared protection = Password_set | No_password [@@deriving json]
type%shared proof = Password of string | Agreement [@@deriving json]

let%server protection_of myid =
  let%lwt is_set = Os.User.password_set myid in
  Lwt.return (if is_set then Password_set else No_password)

let%server is_password_of myid password =
  match%lwt Os.Db.User.email_of_userid myid with
  | None -> Lwt.return_false
  | Some email -> (
    match%lwt Os.User.verify_password ~email ~password with
    | userid -> Lwt.return (Int64.equal userid myid)
    | exception
        (Os.Db.Wrong_password | Os.Db.Password_not_set | Os.Db.Empty_password)
      ->
        Lwt.return_false
  )

let%server is_enough myid proof =
  let%lwt protection = protection_of myid in
  match protection, proof with
  | Password_set, Password password -> is_password_of myid password
  | No_password, Agreement -> Lwt.return_true
  | Password_set, Agreement | No_password, Password _ -> Lwt.return_false

let%server delete_user myid =
  let%lwt {Account_db.avatar; photos; reviews} = Account_db.delete myid in
  let%lwt () = Avatar.delete_file avatar in
  let%lwt () = Lwt_list.iter_s Photo_file.delete photos in
  let%lwt () = Os.Session.disconnect_all ~forget:true () in
  Lwt_list.iter_s Reviews.tell_deletion reviews

let%rpc protection myid () : protection Lwt.t = protection_of myid

let%rpc delete myid (proof : proof) : bool Lwt.t =
  let%lwt is_enough = is_enough myid proof in
  let%lwt () = if is_enough then delete_user myid else Lwt.return_unit in
  Lwt.return is_enough

let%client ask_password () =
  let title = [%i18n S.delete_account] in
  let password =
    Text_field.make "" ~kind:`Password
      ~a:[F.a_required (); F.a_autocomplete (`Tokens ["current-password"])]
      ~label:[%i18n S.your_password ~capitalize:true]
  in
  let%lwt () =
    Popup_form.show ~title ~button:title
      (fun _ -> [F.p [F.txt [%i18n S.delete_account_warning]]; password])
      (fun () ->
        let%lwt is_deleted = delete (Password (Text_field.text password)) in
        Lwt.return
          (if is_deleted then Ok Lwt.return else Error [%i18n S.wrong_password])
      )
  in
  Text_field.focus password; Lwt.return_unit

(* Refused if the user has chosen a password in the meantime, in another tab *)
let%client rec ask () =
  match%lwt protection () with
  | Password_set -> ask_password ()
  | No_password ->
      let%lwt agreed =
        Popup.confirm_deletion [%i18n S.delete_account_question]
      in
      if agreed
      then
        let%lwt is_deleted = delete Agreement in
        if is_deleted then Lwt.return_unit else ask ()
      else Lwt.return_unit

let%shared button () =
  Control.button ~icon:Trash [%i18n S.delete_account]
    ~a:[Eliom.Content.Html.F.a_onclick [%client fun _ -> Error_report.async ask]]
