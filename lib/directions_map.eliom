open%shared Ocsimap_domain
open%client Eliom.Content.Html

type%shared ends = Location.t option * Location.t option

let%shared location stop = Option.map Location.exact (Stop.position stop)

let%shared known_ends origin destination =
  match location origin, location destination with
  | (Some _, Some _) as ends -> Some ends
  | None, _ | _, None -> None

let%client locate origin destination =
  let locate stop =
    match location stop with
    | Some _ as location -> Lwt.return location
    | None -> Device_position.get ()
  in
  Lwt.both (locate origin) (locate destination)

let%client positions (from, to_) =
  Option.map Location.position from, Option.map Location.position to_

(* The road between two positions, or the reason why there is none *)
let%client find_routes ends profile =
  match ends with
  | Some origin, Some destination ->
      Map_engine.find_routes profile ~origin ~destination
  | None, _ | _, None -> Lwt.return (Itinerary.Failed No_position)

(* Asks once for each answer: for the three modes together, then for what the
   user prefers. *)
let%client rec answer_all ?(asked = []) ends itinerary change =
  let profiles =
    List.filter
      (fun profile -> not (List.mem profile asked))
      (Itinerary.awaited (React.S.value itinerary))
  in
  let answer profile =
    let%lwt answer = find_routes ends profile in
    change (Itinerary.add profile answer);
    Lwt.return_unit
  in
  let answer_next () =
    let%lwt _ = Lwt_react.E.next (React.S.changes itinerary) in
    (* A change must not make another one before it ends. *)
    let%lwt () = Lwt.pause () in
    answer_all ~asked:(profiles @ asked) ends itinerary change
  in
  Lwt.join (answer_next () :: List.map answer profiles)

let%client route_markers change profile answer =
  match answer with
  | Itinerary.Awaited | Failed _ -> []
  | Proposed ({selected; _} as proposals) ->
      let mode = Route_profile.mode profile in
      let choose rank element =
        Manip.Ev.onclick element (fun _ ->
            change (Itinerary.select_alternative rank);
            true
        )
      in
      let alternative rank proposal =
        Option.map
          (fun marker ->
            let position, element = Marker.view marker in
            choose rank element; position, element
          )
          (Marker.route Alternative_route mode proposal)
      in
      let selected =
        Option.map Marker.view (Marker.route Route mode selected)
      in
      List.filter_map Fun.id
        (List.mapi alternative (Selection.others proposals) @ [selected])

let%client draw ends change (profile, answer) is_film =
  let routes =
    match answer with
    | Itinerary.Proposed {selected; _} when is_film -> [selected]
    | Proposed ({selected; _} as proposals) ->
        selected :: Selection.others proposals
    | Awaited | Failed _ -> []
  in
  Map_engine.show_routes routes;
  (* The film has its own markers. *)
  if not is_film
  then Map_engine.set_markers (route_markers change profile answer @ ends)

(* The positions that only the device knows were not in the subject of the
   page. *)
let%client show_ends ~origin ~destination = function
  | Some from, Some to_ -> (
    match Stop.position origin, Stop.position destination with
    | Some _, Some _ -> ()
    | None, _ | _, None -> Ocsimap_map.show_subject [from; to_]
  )
  | None, _ | _, None -> ()

let%client start ~origin ~destination ends panel player itinerary change =
  (* The page is active just before the map displays it. *)
  let%lwt () = Lwt.pause () in
  let ends = positions ends in
  show_ends ~origin ~destination ends;
  let view ends =
    List.map Marker.view (Marker.ends ~origin ~destination ends)
  in
  let markers = view ends and arrival = view (None, snd ends) in
  let answer =
    (* Comparing all the positions of the routes would take time. *)
    React.S.map
      ~eq:(fun (profile, answer) (new_profile, new_answer) ->
        profile = new_profile && answer == new_answer
      )
      (fun itinerary -> Itinerary.(profile itinerary, answer itinerary))
      itinerary
  in
  Eliom.Lib.Dom_reference.retain (To_dom.of_div panel)
    ~keep:(React.S.l2 (draw markers change) answer (Ride_view.is_showing player));
  Lwt.join
    [ answer_all ends itinerary change
    ; Ride_view.serve player ~markers:arrival (fun () ->
          Itinerary.selected_route (React.S.value itinerary)
      )
    ]

let%client touch change = function
  | Map_engine.Tap (Alternative rank) ->
      change (Itinerary.select_alternative rank);
      Lwt.return_unit
  | (Tap (Place _ | Ground _) | Long_press _) as touch ->
      Ocsimap_container.open_touched touch
