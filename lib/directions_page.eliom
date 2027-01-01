open%shared Ocsimap_domain
open%shared Eliom.Content.Html

(* A link says where the user is, lives or works only if they agree. *)

let%client confirm = function
  | [] -> Lwt.return_true
  | stops ->
      let stops = String.concat ", " (List.map Stop_view.name stops) in
      Ot.Popup.confirm
        [F.p [F.txt [%i18n S.share_private_question ~stops]]]
        [F.txt [%i18n S.share_link]]
        [F.txt [%i18n S.cancel]]

let%client public_endpoint stop position =
  if Stop.is_private stop
  then Option.map (fun position -> Endpoint.Point position) position
  else Some (Stop.endpoint stop)

let%client share ~origin ~destination ends profile =
  let%lwt from, to_ = ends in
  match
    ( public_endpoint origin (Option.map Location.position from)
    , public_endpoint destination (Option.map Location.position to_) )
  with
  | None, _ | _, None ->
      Os.Msg.msg ~level:`Err [%i18n S.position_unavailable];
      Lwt.return_unit
  | origin_endpoint, destination_endpoint -> (
    match%lwt confirm (List.filter Stop.is_private [origin; destination]) with
    | false -> Lwt.return_unit
    | true ->
        Sharing.copy_link
          (Eliom.Eliom_uri.make_string_uri ~absolute:true
             ~service:Directions_services.directions_service
             (Directions_services.parameters
                { origin = origin_endpoint
                ; destination = destination_endpoint
                ; profile
                }
             )
          )
  )

let%shared summary ends itinerary =
  match Itinerary.answer itinerary with
  | Awaited when Option.is_none ends -> [%i18n S.position_awaited]
  | Awaited -> [%i18n S.routes_awaited]
  | Failed No_route -> [%i18n S.no_route]
  | Failed Outside_map -> [%i18n S.outside_map]
  | Failed No_data -> [%i18n S.routes_unavailable]
  | Failed No_position -> [%i18n S.position_unavailable]
  | Proposed {selected = {route = {duration; length; _}; _}; _} ->
      let arrival = Clock.add (Local_clock.of_date (Os.Date.now ())) duration in
      [%i18n
        S.arrival ~distance:(Notation.distance length)
          ~time:(Notation.clock arrival)]

let%shared stops request ~origin ~destination =
  let stop label stop request =
    F.li
      [ Link.make
          [F.small [F.txt label]; F.strong [F.txt (Stop_view.name stop)]]
          (Directions_services.link request)
      ]
  in
  F.div
    ~a:[F.a_class ["ocsimap-stops"]]
    [ F.ol
        [ stop [%i18n S.stop_from] origin
            {request with Directions_services.origin = None}
        ; stop [%i18n S.stop_to] destination {request with destination = None}
        ]
    ; Control.icon_link Swap [%i18n S.swap]
        (Directions_services.link
           { request with
             origin = request.destination
           ; destination = request.origin
           }
        )
    ]

let%shared rough_position ends =
  let locations =
    Option.fold ends ~none:[] ~some:(fun (from, to_) ->
        List.filter_map Fun.id [from; to_]
    )
  in
  let note location =
    Row.note
      (String.concat " "
         [Notation.rough_position location; [%i18n S.replace_rough_position]]
      )
  in
  F.div (List.map note (List.filter Location.is_rough locations))

let%shared fastest itinerary mode =
  match Itinerary.compared itinerary mode with
  | Awaited -> "…"
  | Failed _ -> "–"
  | Proposed {selected = {route = {duration; _}; _}; _} ->
      Notation.duration duration

let%shared mode_choice itinerary profile prefer =
  let choice mode =
    { Choice.checked =
        Eliom.Shared.React.S.map
          [%shared fun profile -> Route_profile.mode profile = ~%mode]
          profile
    ; choose =
        [%client
          (fun () -> ~%prefer (Route_profile.of_mode ~%mode) : unit -> unit)]
    ; contents =
        [ Icon.view (Icon.of_travel_mode mode)
        ; Hidden.text (Notation.travel_mode mode)
        ; F.strong
            [ R.txt
                (Eliom.Shared.React.S.map
                   [%shared fun itinerary -> fastest itinerary ~%mode]
                   itinerary
                )
            ]
        ]
    }
  in
  Choice.make Tabs ~legend:[%i18n S.travel_mode] ~name:"mode"
    (List.map choice Travel_mode.all)

let%shared cycling_choice profile prefer =
  let choice style =
    let cycling = Route_profile.Cycling style in
    { Choice.checked =
        Eliom.Shared.React.S.map
          [%shared fun profile -> profile = ~%cycling]
          profile
    ; choose = [%client (fun () -> ~%prefer ~%cycling : unit -> unit)]
    ; contents = [F.txt (Notation.cycling_style style)]
    }
  in
  let is_hidden =
    Eliom.Shared.React.S.map
      [%shared
        fun profile ->
          match Route_profile.mode profile with
          | Cycling -> false
          | Walking | Driving -> true]
      profile
  in
  F.div
    ~a:[R.filter_attrib (F.a_hidden `Hidden) is_hidden]
    [ Choice.make Pills ~legend:[%i18n S.cycling_style] ~name:"cycling-style"
        (List.map choice Route_profile.cycling_styles)
    ]

(* They do not say which one is selected: the cards do not change when the user
   prefers another one. *)
let%shared proposals itinerary =
  match Itinerary.answer itinerary with
  | Proposed proposals -> Selection.to_list proposals
  | Awaited | Failed _ -> []

let%shared rank itinerary =
  match Itinerary.answer itinerary with
  | Proposed proposals -> Selection.rank proposals
  | Awaited | Failed _ -> 0

let%shared card {Proposal.merit; route = {duration; length; _}} =
  F.
    [ strong [txt (Notation.duration duration)]
    ; span [txt (Notation.merit merit)]
    ; small [txt (Notation.distance length)]
    ]

let%shared route_choice ~selected change proposals =
  let choice rank proposal =
    { Choice.checked =
        Eliom.Shared.React.S.map
          [%shared fun selected -> selected = ~%rank]
          selected
    ; choose =
        [%client (fun () -> ~%change (Itinerary.select ~%rank) : unit -> unit)]
    ; contents = card proposal
    }
  in
  match proposals with
  | [] -> F.div []
  | _ :: _ ->
      F.div
        [ Choice.make Cards ~legend:[%i18n S.route] ~name:"route"
            (List.mapi choice proposals)
        ]

(* The elements cannot be compared with ( = ): they contain functions. *)
let%shared reactive view signal =
  R.node (Eliom.Shared.React.S.map ~eq:[%shared ( == )] view signal)

let%client write_address request =
  Eliom.Client.change_url ~replace:true ~keep_nl_params:`All
    ~service:Directions_services.directions_service
    (Directions_services.parameters request)

let%shared share_button profile ~origin ~destination ends =
  let share =
    [%client
      fun _ ->
        Lwt.async (fun () ->
            share ~origin:~%origin ~destination:~%destination ~%ends
              (React.S.value ~%profile)
        )]
  in
  Control.button ~icon:Share [%i18n S.share_link] ~a:[D.a_onclick share]

let%shared ride_button player itinerary =
  let is_impossible =
    Eliom.Shared.React.S.map
      [%shared
        fun itinerary ->
          match Itinerary.selected_route itinerary with
          | Some route -> not (Ride.is_possible route)
          | None -> true]
      itinerary
  in
  Control.icon_button Play [%i18n S.ride]
    ~a:
      [ F.a_title [%i18n S.ride]
      ; R.filter_attrib (F.a_disabled ()) is_impossible
      ; F.a_onclick [%client fun _ -> Ride_view.start ~%player]
      ]

let%shared contents
    request ~origin ~destination ends known_ends itinerary change =
  let prefer =
    [%client
      ( fun profile ->
          ~%change (Itinerary.prefer profile);
          write_address {~%request with profile}
        : Route_profile.t -> unit
      )]
  in
  let profile =
    Eliom.Shared.React.S.map [%shared Itinerary.profile] itinerary
  in
  let selected = Eliom.Shared.React.S.map [%shared rank] itinerary in
  let stops =
    [%shared
      fun profile ->
        stops
          {~%request with Directions_services.profile}
          ~origin:~%origin ~destination:~%destination]
  in
  D.div
    [ reactive stops profile
    ; F.div
        ~a:[F.a_role ["status"]]
        [reactive [%shared rough_position] known_ends]
    ; mode_choice itinerary profile prefer
    ; cycling_choice profile prefer
    ; reactive
        [%shared route_choice ~selected:~%selected ~%change]
        (Eliom.Shared.React.S.map ~eq:[%shared List.equal ( == )]
           [%shared proposals] itinerary
        )
    ; Control.row [share_button profile ~origin ~destination ends]
    ]

let%shared make request ~origin ~destination =
  let itinerary, set_itinerary =
    Eliom.Shared.React.S.create ~eq:[%shared ( == )]
      (Itinerary.start request.Directions_services.profile)
  in
  let change =
    [%client
      ( fun change -> ~%set_itinerary (change (React.S.value ~%itinerary))
        : (Itinerary.t -> Itinerary.t) -> unit
      )]
  in
  let player = [%client (Ride_view.make () : Ride_view.t)] in
  let ends =
    [%client
      (Directions_map.locate ~%origin ~%destination : Directions_map.ends Lwt.t)]
  in
  let known_ends, set_known_ends =
    Eliom.Shared.React.S.create (Directions_map.known_ends origin destination)
  in
  let contents =
    contents request ~origin ~destination ends known_ends itinerary change
  in
  ignore
    [%client
      ( Eliom.Client.Page_status.while_active (fun () ->
            let%lwt ends = ~%ends in
            ~%set_known_ends (Some ends);
            Directions_map.start ~origin:~%origin ~destination:~%destination
              ends ~%contents ~%player ~%itinerary ~%change
        )
        : unit
      )];
  let cap =
    Cap.titled Route
      ~back:(Stop_view.page destination)
      ~action:(ride_button player itinerary)
      [ F.h1 [F.txt (Stop_view.name destination)]
      ; F.p
          ~a:[F.a_role ["status"]]
          [ R.txt
              (Eliom.Shared.React.S.l2 [%shared summary] known_ends itinerary)
          ]
      ]
  in
  ( Panel.make Medium ~title:[%i18n S.itinerary] ~cap [contents]
  , [%client (Directions_map.touch ~%change : Map_engine.touch -> unit Lwt.t)] )
