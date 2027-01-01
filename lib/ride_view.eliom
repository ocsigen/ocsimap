open%client Ocsimap_domain
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt
open%client Eliom.Content.Html

type%server t
type%client state = Off | Playing | Paused | Arrived

type%client t =
  { state : state React.S.t
  ; set : state -> unit
  ; is_showing : bool React.S.t
  ; set_showing : bool -> unit
  }

let%client make () =
  let state, set = React.S.create Off in
  let is_showing, set_showing = React.S.create false in
  { state
  ; set = (fun state -> set state)
  ; is_showing
  ; set_showing = (fun is_showing -> set_showing is_showing)
  }

let%client is_showing {is_showing; _} = is_showing
let%client start {set; _} = set (if Flight.is_wanted () then Playing else Paused)

(* The user touches the map or the button. *)
let%client toggle {state; set; _} =
  match React.S.value state with
  | Playing -> set Paused
  | Paused | Arrived -> set Playing
  | Off -> ()

let%client changed {state; _} =
  Lwt.map ignore (Lwt_react.E.next (React.S.changes state))

let%client moved () = Lwt_react.E.next Map_engine.moves

(* It cancels the others at once, but it may be an event, which must not make
   another one before it ends. *)
let%client first promises =
  let%lwt first = Lwt.pick promises in
  let%lwt () = Lwt.pause () in
  Lwt.return first

(* ---- The film ---- *)

type%client film =
  { ride : Ride.t
  ; time : float React.S.t
  ; set_time : float -> unit
  ; moment : Ride.moment React.S.t
  }

let%client film ride =
  let time, set_time = React.S.create 0. in
  { ride
  ; time
  ; set_time = (fun time -> set_time time)
  ; moment = React.S.map (Ride.at ride) time
  }

let%client viewpoint {moment; _} = (React.S.value moment).viewpoint

let%client show film time =
  film.set_time time;
  Map_engine.look (viewpoint film)

let%client has_ended {ride; time; _} = React.S.value time >= Ride.duration ride

let%client roll film =
  let rec next clock =
    let%lwt clock, elapsed = Flight.next_frame clock in
    show film
      (Float.min (Ride.duration film.ride) (React.S.value film.time +. elapsed));
    if has_ended film then Lwt.return_unit else next clock
  in
  if has_ended film then show film 0.;
  let%lwt () = Flight.to_ (fun () -> viewpoint film) in
  next (Flight.now ())

(* Until the user wants to see the map from above *)
let%client rec follow_state ({state; set; _} as player) film =
  match React.S.value state with
  | Off -> Lwt.return_unit
  | Paused | Arrived ->
      let%lwt () = first [changed player] in
      follow_state player film
  | Playing ->
      let next state promise = Lwt.map (fun () -> state) promise in
      let%lwt next =
        first
          [ next None (changed player)
          ; next (Some Paused) (moved ())
          ; next (Some Arrived) (roll film)
          ]
      in
      (* Unless the user has just chosen something else *)
      if React.S.value state = Playing then Option.iter set next;
      follow_state player film

(* What plays shows the new time at its next frame. *)
let%client move_to {state; set; _} film time =
  match React.S.value state with
  | Playing -> film.set_time time
  | Arrived -> set Paused; show film time
  | Paused | Off -> show film time

let%client rec escape () =
  let%lwt event = Lwt_js_events.keydown Dom_html.document in
  match Dom_html.Keyboard_code.of_event event with
  | Escape -> Lwt.return_unit
  | _ -> escape ()

let%client traveller () =
  D.div
    ~a:[D.a_class ["ocsimap-traveller"]]
    [F.span ~a:[F.a_class ["ocsimap-traveller-arrow"]] [Icon.view Navigation]]

let%client turn traveller heading =
  (To_dom.of_div traveller)##.style##setProperty
    (Js.string "--heading")
    (Js.string (Printf.sprintf "%.1fdeg" heading))
    Js.undefined
  |> ignore

let%client milestone (position, left) =
  let number = Notation.distance left in
  ( left
  , Marker.view
      (Marker.milestone ~number ~label:(Spoken number) Route Flag position) )

(* The markers of the film, while the traveller moves and passes the
   milestones. They are only a part of the map. *)
let%client place_markers player markers {ride; moment; _} =
  let milestones = List.map milestone (Ride.milestones ride) in
  let traveller = traveller () in
  List.iter
    (fun element -> Manip.Ev.onclick element (fun _ -> toggle player; true))
    (traveller :: List.map snd (List.map snd milestones @ markers));
  React.S.map
    (fun {Ride.position; heading; distance_left; _} ->
      turn traveller heading;
      let next (left, marker) =
        if Distance.compare left distance_left < 0 then Some marker else None
      in
      Map_engine.set_markers
        (List.filter_map next milestones @ markers @ [position, traveller])
    )
    moment

(* ---- The controls ---- *)

let%client left {Ride.distance_left; time_left; _} =
  [%i18n
    S.ride_left
      ~distance:(Notation.distance distance_left)
      ~duration:(Notation.duration time_left)]

let%client text state moment =
  match state with
  | Arrived -> [%i18n S.ride_arrived]
  | Off | Playing | Paused -> left moment

let%client play_button ({state; _} as player) =
  let contents = function
    | Playing -> [Icon.view Pause; Hidden.text [%i18n S.ride_pause]]
    | Off | Paused -> [Icon.view Play; Hidden.text [%i18n S.ride_play]]
    | Arrived -> [Icon.view Replay; Hidden.text [%i18n S.ride_again]]
  in
  D.button
    ~a:
      [ D.a_button_type `Button
      ; D.a_class ["ocsimap-icon-button"; "ocsimap-ride-play"]
      ; D.a_onclick (fun _ -> toggle player)
      ]
    [R.node (React.S.map (fun state -> F.span (contents state)) state)]

(* The slider has whole values. *)
let%client slider_steps = 1000

let%client slider player ({ride; time; moment; _} as film) =
  let duration = Ride.duration ride and steps = float slider_steps in
  let slider =
    D.Raw.input
      ~a:
        [ D.a_input_type `Range
        ; D.a_input_max (`Number slider_steps)
        ; D.a_value "0"
        ; D.a_aria "label" [[%i18n S.ride_progress]]
        ; R.a_aria "valuetext" (React.S.map (fun moment -> [left moment]) moment)
        ]
      ()
  in
  let node = To_dom.of_input slider in
  let follow time =
    node##.value :=
      Js.string
        (string_of_int (Float.to_int (Float.round (steps *. time /. duration))))
  in
  Eliom.Lib.Dom_reference.retain node ~keep:(React.S.map follow time);
  Lwt_js_events.(
    async (fun () ->
        inputs node (fun _ _ ->
            Option.iter
              (fun value -> move_to player film (value *. duration /. steps))
              (float_of_string_opt (Js.to_string node##.value));
            Lwt.return_unit
        )
    )
  );
  slider

let%client controls player ({moment; _} as film) =
  let play_button = play_button player in
  let controls =
    D.div
      ~a:
        [ D.a_class ["ocsimap-ride"]
        ; D.a_role ["region"]
        ; D.a_aria "label" [[%i18n S.ride]]
        ]
      [ Cap.make Route [F.p [R.txt (React.S.l2 text player.state moment)]]
      ; F.div
          ~a:[F.a_class ["ocsimap-ride-controls"]]
          [ play_button
          ; slider player film
          ; Control.button ~icon:Map [%i18n S.view_from_above]
              ~a:[F.a_onclick (fun _ -> player.set Off)]
          ]
      ]
  in
  controls, play_button

(* ---- From the start to the end ---- *)

let%client play player ~markers ride =
  let film = film ride in
  let placed = place_markers player markers film in
  let controls, play_button = controls player film in
  let focused = Dom_html.document##.activeElement in
  Manip.appendToBody controls;
  (To_dom.of_button play_button)##focus;
  if not (Flight.is_wanted ()) then show film 0.;
  let%lwt () =
    Lwt.finalize
      (fun () ->
        Ocsimap_map.during_film
          ~on_touch:(fun () -> toggle player)
          (fun () -> Lwt.pick [follow_state player film; escape ()])
      )
      (fun () -> React.S.stop placed; Manip.removeSelf controls; Lwt.return_unit)
  in
  (* It was hidden until now. *)
  Js.Opt.iter focused (fun element -> element##focus);
  Lwt.return_unit

(* Shows the whole route again, unless the user does something else. *)
let%client rise player path =
  let fly () =
    match%lwt Map_engine.overview path with
    | Some viewpoint -> Flight.to_ (fun () -> viewpoint)
    | None -> Lwt.return_unit
  in
  let%lwt () = first [changed player; moved (); fly ()] in
  Map_engine.level (); Lwt.return_unit

let%client stop {set; set_showing; _} = set Off; set_showing false

let%client play_route player ~markers ({Route.path; _} as route) =
  match Ride.make route with
  | None -> stop player; Lwt.return_unit
  | Some ride ->
      player.set_showing true;
      let%lwt () = play player ~markers ride in
      stop player; rise player path

let%client rec serve_next player ~markers route =
  let%lwt () =
    match React.S.value player.state, route () with
    | Off, _ -> first [changed player]
    | (Playing | Paused | Arrived), Some route ->
        play_route player ~markers route
    | (Playing | Paused | Arrived), None -> stop player; Lwt.return_unit
  in
  serve_next player ~markers route

let%client serve player ~markers route =
  Map_engine.prepare_film ();
  (* The user may have left the page during a film. *)
  stop player;
  serve_next player ~markers route
