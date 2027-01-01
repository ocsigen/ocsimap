open%client Ocsimap_domain
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

let%client reduced_motion =
  Dom_html.window##matchMedia (Js.string "(prefers-reduced-motion: reduce)")

let%client is_wanted () = not (Js.to_bool reduced_motion##.matches)

type%client clock = float

let%client now () = Js.to_float Performance.performance##now /. 1000.
let%client longest_frame = 0.1

let%client next_frame previous =
  let%lwt () = Lwt_js_events.request_animation_frame () in
  let time = now () in
  Lwt.return (time, Float.min longest_frame (time -. previous))

(* Starts and stops smoothly. *)
let%client ease progress = progress *. progress *. (3. -. (2. *. progress))

let%client fly start goal ~duration =
  let rec go clock progress =
    let%lwt clock, elapsed = next_frame clock in
    let progress = Float.min 1. (progress +. (elapsed /. duration)) in
    Map_engine.look (Viewpoint.between start (goal ()) (ease progress));
    if progress < 1. then go clock progress else Lwt.return_unit
  in
  go (now ()) 0.

let%client to_ goal =
  let {Viewpoint.height; _} = goal () in
  let%lwt start = Map_engine.viewpoint ~height in
  let duration =
    match start with
    | Some start when is_wanted () -> Viewpoint.flight start (goal ())
    | Some _ | None -> 0.
  in
  match start with
  | Some start when duration > 0. -> fly start goal ~duration
  | Some _ | None ->
      Map_engine.look (goal ());
      Lwt.return_unit
