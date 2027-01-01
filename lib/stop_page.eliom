open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

type%shared side = Origin | Destination

let%shared link side (request : Directions_services.request) endpoint =
  let stop = Some endpoint in
  Directions_services.link
    ( match side with
    | Origin -> {request with origin = stop}
    | Destination -> {request with destination = stop}
    )

let%shared question = function
  | Origin -> [%i18n S.where_from]
  | Destination -> [%i18n S.search_placeholder]

let%shared stop_row side request stop =
  Row.link
    (Icon.view (Stop_view.icon stop))
    ~title:[txt (Stop_view.name stop)]
    ~detail:(List.map txt (Option.to_list (Stop_view.detail stop)))
    (link side request (Stop.endpoint stop))

let%shared recent_searches side request = function
  | [] -> []
  | _ :: _ as recents ->
      let row found =
        Suggestion_view.row (Suggestion.Found found) ~destination:(fun _ ->
            link side request (Stop_finder.endpoint found)
        )
      in
      [Row.titled_list [%i18n S.recently] (List.map row recents)]

let%shared address_rows side request = function
  | [] -> []
  | _ :: _ as addresses ->
      let row address = stop_row side request (Mine address) in
      [Row.list (List.map row addresses)]

let%shared known_stops side request =
  let%lwt addresses, recents =
    Lwt.both (Stops.my_addresses ()) (Search_recents.get ())
  in
  Lwt.return
    (address_rows side request addresses @ recent_searches side request recents)

let%shared make side request other =
  let%lwt known_stops =
    Ot.Spinner.with_spinner ~fail:Error_report.view (known_stops side request)
  in
  let title = question side in
  let back =
    Option.fold other ~some:Stop_view.page
      ~none:(Link.to_ Os.Services.main_service ())
  in
  let choose =
    [%client
      ( fun endpoint -> Link.follow (link ~%side ~%request endpoint)
        : Endpoint.t -> unit Lwt.t
      )]
  in
  let panel =
    Panel.make Medium ~title
      ~cap:(Stop_finder.cap ~title ~back choose)
      [ Row.list [stop_row side request Here]
      ; known_stops
      ; Row.note [%i18n S.touch_the_map]
      ]
  in
  Lwt.return
    ( panel
    , [%client (Stop_finder.touch ~%choose : Map_engine.touch -> unit Lwt.t)]
    )
