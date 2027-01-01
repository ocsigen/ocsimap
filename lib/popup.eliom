open%client Eliom.Content.Html

let%client show ?onclose ~title contents =
  let%lwt dialog =
    Ot.Popup.popup ?onclose
      ~a:
        [ D.a_role ["dialog"]
        ; D.a_aria "modal" ["true"]
        ; D.a_aria "label" [title]
        ; D.a_tabindex (-1)
        ]
      ~close_button:[Ot.Icons.F.close (); Hidden.text [%i18n S.close]]
      ~close_on_background_click:true
      (fun close -> Lwt.return (F.div (F.h2 [F.txt title] :: contents close)))
  in
  (To_dom.of_element dialog)##focus;
  Lwt.return_unit

let%client confirm_deletion question =
  Ot.Popup.confirm
    [F.p [F.txt question]]
    [F.txt [%i18n S.delete]]
    [F.txt [%i18n S.cancel]]
