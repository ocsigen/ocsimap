open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

let%client not_copied () = Os.Msg.msg ~level:`Err [%i18n S.link_not_copied]

let%client copy_link address =
  if Clipboard.is_supported ()
  then (
    match%lwt
      Promise.to_lwt ((Clipboard.clipboard ())##writeText (Js.string address))
    with
    | () ->
        Os.Msg.msg ~level:`Msg [%i18n S.link_copied];
        Lwt.return_unit
    | exception (Promise.Rejected _ as e) ->
        Error_report.log e; not_copied (); Lwt.return_unit
  )
  else (not_copied (); Lwt.return_unit)
