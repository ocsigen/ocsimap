open%shared Ocsimap_domain
open%client Js_of_ocaml

let%server get () =
  match Os.Current_user.Opt.get_current_userid () with
  | None -> Lwt.return Preferences.default
  | Some myid -> Preferences_db.find myid

let%client preferences = ref Preferences.default
let%client get () = Lwt.return !preferences

(* The pages get the attribute from [theme_attribute], except the one on the
   screen. *)
let%client follow ({Preferences.theme; _} as preferred) =
  preferences := preferred;
  Dom_html.document##.documentElement##setAttribute
    (Js.string "data-theme")
    (Js.string (Preferences.string_of_theme theme));
  Map_engine.set_theme theme

let%server () =
  Os.Session.on_start_connected_process (fun myid ->
      let%lwt preferences = Preferences_db.find myid in
      ignore [%client (follow ~%preferences : unit)];
      Lwt.return_unit
  )

let%rpc save myid (change : Preferences.change) : unit Lwt.t =
  Preferences_db.change myid change

let%client change change =
  let%lwt () = save change in
  follow (Preferences.apply change !preferences);
  Lwt.return_unit

let%shared theme_attribute {Preferences.theme; _} =
  Eliom.Content.Html.F.a_user_data "theme" (Preferences.string_of_theme theme)
