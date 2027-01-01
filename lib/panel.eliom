open%shared Eliom.Content.Html
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

type%shared height = Low | Medium | High
type%shared t = {title : string; elt : Html_types.div D.elt}

let%shared title {title; _} = title

let%shared view {elt; _} =
  (elt : Html_types.div D.elt :> [> Html_types.div] D.elt)

(* The style sheet has the same values: it places the panel before the client
   program starts. *)
let%shared stop_of_height = function
  | Low -> `Px 374
  | Medium -> `Percent 50
  | High -> `Percent 100

let%shared class_of_height = function
  | Low -> "ocsimap-panel-low"
  | Medium -> "ocsimap-panel-medium"
  | High -> "ocsimap-panel-high"

(* What is visible of the panel, in pixels *)
let%client visible_height panel (stop : Ot.Tongue.simple_stop) =
  let height = (To_dom.of_div panel)##.offsetHeight in
  match stop with
  | `Px pixels -> min pixels height
  | `Percent percent ->
      min (percent * React.S.value Ot.Size.height / 100) height
  | `Full_content -> height

(* On a large window, the panel is beside the map. A panel that hides the whole
   map does not change what it shows. *)
let%client covered panel visible_height : Map_engine.covered =
  let width, height = React.S.value Ot.Size.width_height in
  let panel = To_dom.of_div panel in
  let right = panel##.offsetLeft + panel##.offsetWidth in
  if right < width
  then {left = right; bottom = 0}
  else {left = 0; bottom = min visible_height (height / 2)}

(* What floats over the map stays above the panel. *)
let%client lift_controls visible_height =
  Dom_html.document##.body##.style##setProperty
    (Js.string "--covered")
    (Js.string (Printf.sprintf "%dpx" visible_height))
    Js.undefined
  |> ignore

let%client is_high panel visible_height =
  visible_height >= (To_dom.of_div panel)##.offsetHeight

(* The contents only scroll in a panel that cannot go higher: until then, a
   finger moves the panel. *)
let%client let_scroll panel contents visible_height =
  if is_high panel visible_height
  then Manip.Class.remove contents "ocsimap-panel-lowered"
  else Manip.Class.add contents "ocsimap-panel-lowered"

let%client follow panel contents (tongue : Ot.Tongue.tongue) =
  let arrive stop _window =
    let visible_height = visible_height panel stop in
    lift_controls visible_height;
    Map_engine.set_covered (covered panel visible_height)
  in
  let keep signal =
    Eliom.Lib.Dom_reference.retain (To_dom.of_div panel) ~keep:signal
  in
  keep (React.S.l2 arrive tongue.stop_signal_before Ot.Size.width_height);
  keep (React.S.map (let_scroll panel contents) tongue.px_signal_after);
  keep (React.S.map lift_controls tongue.swipe_pos)

(* For those who do not use their fingers *)
let%client raise_or_lower panel (tongue : Ot.Tongue.tongue) move =
  let stop = React.S.value tongue.stop_signal_before in
  move
    ( if is_high panel (visible_height panel stop)
      then `Percent 50
      else `Percent 100
    )

(* The keyboard of a phone covers the bottom of the window. *)
let%client raise_for_keyboard panel move =
  let is_text element =
    match Dom_html.tagged element with
    | Input input ->
        List.mem
          (Js.to_string input##._type)
          ["search"; "text"; "email"; "tel"; "password"]
    | Textarea _ -> true
    | _ -> false
  in
  Lwt.async (fun () ->
      Lwt_js_events.focuses ~use_capture:true (To_dom.of_div panel)
        (fun event _ ->
          if Js.Opt.case event##.target (fun () -> false) is_text
          then move (`Percent 100);
          Lwt.return_unit
      )
  )

let%shared make height ~title ~cap contents =
  let contents = D.div ~a:[D.a_class ["ocsimap-panel-contents"]] contents in
  let handle =
    D.button
      ~a:
        [ D.a_button_type `Button
        ; D.a_class ["ocsimap-panel-handle"]
        ; D.a_aria "label" [[%i18n S.raise_or_lower_panel]]
        ]
      []
  in
  let initial = stop_of_height height in
  let moves =
    [%client
      ( React.E.create ()
        : Ot.Tongue.simple_stop React.E.t
          * (?step:React.step -> Ot.Tongue.simple_stop -> unit)
      )]
  in
  let tongue =
    Ot.Tongue.tongue
      ~a:
        [ D.a_class ["ocsimap-panel"; class_of_height height]
        ; D.a_role ["region"]
        ; D.a_aria "label" [title]
        ]
      ~stops:[`Px 140; `Percent 50; `Percent 100]
      ~init:initial
      ~update:
        [%client
          ( React.E.select
              [ fst ~%moves
              ; React.E.map (fun _ -> ~%initial) (React.S.changes Ot.Size.height)
              ]
            : Ot.Tongue.simple_stop React.E.t
          )]
      [handle; cap; contents]
  in
  let elt = tongue.elt in
  ignore
    [%client
      ( Eliom.Client.onload (fun () -> follow ~%elt ~%contents ~%tongue);
        raise_for_keyboard ~%elt (snd ~%moves);
        Manip.Ev.onclick ~%handle (fun _ ->
            raise_or_lower ~%elt ~%tongue (snd ~%moves);
            true
        )
        : unit
      )];
  {title; elt}
