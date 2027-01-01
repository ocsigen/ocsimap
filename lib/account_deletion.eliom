open%client Eliom.Content.Html

let%server delete_user myid =
  let%lwt {Account_db.avatar; photos; reviews} = Account_db.delete myid in
  let%lwt () = Avatar.delete_file avatar in
  let%lwt () = Lwt_list.iter_s Photo_file.delete photos in
  let%lwt () = Os.Session.disconnect_all ~forget:true () in
  Lwt_list.iter_s Reviews.tell_deletion reviews

let%rpc delete myid (current_password : string option) : bool Lwt.t =
  match%lwt Os.Current_user.check_current_password current_password with
  | Ok () ->
      let%lwt () = delete_user myid in
      Lwt.return_true
  | Error _ -> Lwt.return_false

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
        let%lwt is_deleted = delete (Some (Text_field.text password)) in
        Lwt.return
          (if is_deleted then Ok Lwt.return else Error [%i18n S.wrong_password])
      )
  in
  Text_field.focus password; Lwt.return_unit

(* Refused if the password is needed in the meantime: the user has chosen one in
   another tab, or has recovered the account too long ago *)
let%client rec ask () =
  if%lwt Os.Current_user.needs_current_password ()
  then ask_password ()
  else if%lwt Popup.confirm_deletion [%i18n S.delete_account_question]
  then
    let%lwt is_deleted = delete None in
    if is_deleted then Lwt.return_unit else ask ()

let%shared button () =
  Control.button ~icon:Trash [%i18n S.delete_account]
    ~a:[Eliom.Content.Html.F.a_onclick [%client fun _ -> Error_report.async ask]]
