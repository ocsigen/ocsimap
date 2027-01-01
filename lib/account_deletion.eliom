open%client Eliom.Content.Html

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

let%server delete_user myid =
  let%lwt {Account_db.avatar; photos; reviews} = Account_db.delete myid in
  let%lwt () = Avatar.delete_file avatar in
  let%lwt () = Lwt_list.iter_s Photo_file.delete photos in
  let%lwt () = Os.Session.disconnect_all ~forget:true () in
  Lwt_list.iter_s Reviews.tell_deletion reviews

let%rpc delete myid (password : string) : bool Lwt.t =
  let%lwt is_user = is_password_of myid password in
  let%lwt () = if is_user then delete_user myid else Lwt.return_unit in
  Lwt.return is_user

let%client ask () =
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
        let%lwt is_deleted = delete (Text_field.text password) in
        Lwt.return
          (if is_deleted then Ok Lwt.return else Error [%i18n S.wrong_password])
      )
  in
  Text_field.focus password; Lwt.return_unit
