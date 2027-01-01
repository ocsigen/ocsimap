let%shared contents reason =
  let%lwt box =
    Os.User_view.connection_box
      ~a_placeholder_email:[%i18n S.your_email ~capitalize:true]
      ~a_placeholder_pwd:[%i18n S.your_password ~capitalize:true]
      ~text_keep_me_logged_in:[%i18n S.keep_logged_in ~capitalize:true]
      ~content_popup_forgotpwd:[%i18n S.recover_password ~capitalize:true]
      ~text_button_forgotpwd:[%i18n S.forgot_your_password_q ~capitalize:true]
      ~text_sign_in:[%i18n S.sign_in ~capitalize:true]
      ~text_sign_up:[%i18n S.sign_up ~capitalize:true]
      ~text_send_button:[%i18n S.send ~capitalize:true] ()
  in
  Lwt.return Eliom.Content.Html.F.[p [txt reason]; box]
