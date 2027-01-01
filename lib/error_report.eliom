open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

let%server log e = Logs.err (fun m -> m "%s" (Printexc.to_string e))

let%client log = function
  | Promise.Rejected error -> Console.console##error (Promise.error_to_any error)
  | e -> Logs.err (fun m -> m "%s" (Printexc.to_string e))

let%shared view e =
  log e;
  Lwt.return [Row.note [%i18n S.request_failed]]

let%client catch f =
  try%lwt f () with
  | Lwt.Canceled as e -> Lwt.reraise e
  | e ->
      log e;
      Os.Msg.msg ~level:`Err [%i18n S.request_failed];
      Lwt.return_unit

let%client async f = Lwt.async (fun () -> catch f)
