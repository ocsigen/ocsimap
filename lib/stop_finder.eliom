open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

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
let%client choose_first choose text =
  Error_report.catch (fun () ->
      match%lwt Last_request.answer (fun () -> find text) with
      | None -> Lwt.return_unit
      | Some (found :: _) -> choose (endpoint found)
      | Some [] ->
          Os.Msg.msg ~level:`Err [%i18n S.nothing_found ~query:text];
          Lwt.return_unit
  )

let%client search choose = function
  | Search_field.Suggestion (Found found) -> choose (endpoint found)
  | Suggestion (Category category) ->
      Link.follow (Link.to_ Search_services.category_service category)
  | Text text -> choose_first choose text

let%shared cap ~title ~back choose =
  let field =
    Search_field.make ~label:title
      ~find:[%client (suggest : string -> Suggestion.t list Lwt.t)]
      [%client (search ~%choose : Search_field.choice -> unit Lwt.t)]
  in
  Cap.make Route
    [ div
        ~a:[a_class ["ocsimap-cap-line"]]
        [ Control.icon_link Back [%i18n S.back ~capitalize:true] back
        ; h1 [txt title]
        ]
    ; div ~a:[a_class ["ocsimap-search"]] [Icon.view Search; field]
    ]

let%client touch choose = function
  | Map_engine.Tap (Place {id; _}) -> choose (Endpoint.Place id)
  | Tap (Ground position) | Long_press position -> choose (Point position)
  | Tap (Alternative _) -> Lwt.return_unit
