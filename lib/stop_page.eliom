open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%server home_and_work = function
  | None -> Lwt.return (None, None)
  | Some myid ->
      let%lwt {User_address_db.home; work} = User_address_db.find myid in
      Lwt.return
        ( Option.map (fun home -> Stop.Home home) home
        , Option.map (fun work -> Stop.Work work) work
        )

let%rpc find_stop myid_o (endpoint : Endpoint.t) : Stop.t option Lwt.t =
  match endpoint with
  | Here -> Lwt.return_some Stop.Here
  | Place id ->
      let%lwt place = Place_db.find id in
      Lwt.return (Option.map (fun (place, _) -> Stop.Place place) place)
  | Point position ->
      let%lwt address = Place_db.address_at position in
      Lwt.return_some (Stop.Point {position; address})
  | Home ->
      let%lwt home, _ = home_and_work myid_o in
      Lwt.return home
  | Work ->
      let%lwt _, work = home_and_work myid_o in
      Lwt.return work

let%rpc get_addresses myid_o () : Stop.t list Lwt.t =
  let%lwt home, work = home_and_work myid_o in
  Lwt.return (List.filter_map Fun.id [home; work])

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

let%shared endpoint {Suggestion.kind; position; _} =
  match kind with
  | Place (id, _) -> Endpoint.Place id
  | Street | Address | Town -> Point position

let%client find query =
  Search_field.find query (Bounds.centre (Ocsimap_map.visible ()))

let%client suggest query =
  let%lwt found = find query in
  Lwt.return (List.map (fun found -> Suggestion.Found found) found)

(* Enter chooses the first suggestion, unless the user leaves before it
   comes. *)
let%client choose_first follow text =
  Error_report.catch (fun () ->
      match%lwt Last_request.answer (fun () -> find text) with
      | None -> Lwt.return_unit
      | Some (found :: _) -> follow (endpoint found)
      | Some [] ->
          Os.Msg.msg ~level:`Err [%i18n S.nothing_found ~query:text];
          Lwt.return_unit
  )

let%client choose side request =
  let follow endpoint = Link.follow (link side request endpoint) in
  function
  | Search_field.Suggestion (Found found) -> follow (endpoint found)
  | Suggestion (Category category) ->
      Link.follow (Link.to_ Search_services.category_service category)
  | Text text -> choose_first follow text

let%client touch side request touch =
  let follow endpoint = Link.follow (link side request endpoint) in
  match touch with
  | Map_engine.Tap (Place {id; _}) -> follow (Place id)
  | Tap (Ground position) | Long_press position -> follow (Point position)
  | Tap (Alternative _) -> Lwt.return_unit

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
            link side request (endpoint found)
        )
      in
      [Row.titled_list [%i18n S.recently] (List.map row recents)]

let%shared addresses side request = function
  | [] -> []
  | _ :: _ as addresses ->
      [Row.list (List.map (stop_row side request) addresses)]

let%shared known_stops side request =
  let%lwt stops, recents =
    Lwt.both (get_addresses ()) (Search_recents.get ())
  in
  Lwt.return
    (addresses side request stops @ recent_searches side request recents)

let%shared make side request other =
  let%lwt known_stops =
    Ot.Spinner.with_spinner ~fail:Error_report.view (known_stops side request)
  in
  let title = question side in
  let field =
    Search_field.make ~label:title
      ~find:[%client (suggest : string -> Suggestion.t list Lwt.t)]
      [%client (choose ~%side ~%request : Search_field.choice -> unit Lwt.t)]
  in
  let cap =
    Cap.make Route
      [ div
          ~a:[a_class ["ocsimap-cap-line"]]
          [ Control.icon_link Back [%i18n S.back ~capitalize:true]
              (Option.fold other ~some:Stop_view.page
                 ~none:(Link.to_ Os.Services.main_service ())
              )
          ; h1 [txt title]
          ]
      ; div ~a:[a_class ["ocsimap-search"]] [Icon.view Search; field]
      ]
  in
  let panel =
    Panel.make Medium ~title ~cap
      [ Row.list [stop_row side request Here]
      ; known_stops
      ; Row.note [%i18n S.touch_the_map]
      ]
  in
  Lwt.return
    (panel, [%client (touch ~%side ~%request : Map_engine.touch -> unit Lwt.t)])
