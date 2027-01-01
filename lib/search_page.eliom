open%shared Ocsimap_domain
open%shared Eliom.Content.Html
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

let%shared destination = function
  | Suggestion.Category category ->
      Link.to_ Search_services.category_service category
  | Found {kind = Place (id, _); _} -> Link.to_ Place_services.place_service id
  | Found {kind = Street | Address | Town; position; _} ->
      Link.to_ Place_services.point_service position

let%shared row = Suggestion_view.row ~destination

let%client find query =
  Search_field.suggest query (Bounds.centre (Ocsimap_map.visible ()))

let%client follow = function
  | Search_field.Text text ->
      Link.follow (Link.to_ Search_services.search_service (Some text))
  | Suggestion suggestion -> Link.follow (destination suggestion)

let%shared field query =
  let form name =
    [ Icon.view Search
    ; Search_field.make
        ~a:[D.a_name (Eliom.Parameter.string_of_param_name name)]
        ~focus:(Option.is_none query) ?value:query
        ~label:[%i18n S.search_placeholder]
        ~find:[%client (find : string -> Suggestion.t list Lwt.t)]
        [%client (follow : Search_field.choice -> unit Lwt.t)]
    ; Control.icon_link Close [%i18n S.clear]
        (Link.to_ Os.Services.main_service ())
    ]
  in
  F.Form.get_form
    ~a:[F.a_class ["ocsimap-search"]; F.a_role ["search"]]
    ~service:Search_services.search_service form

let%shared recents () =
  match%lwt Search_recents.get () with
  | [] -> Lwt.return []
  | _ :: _ as recents ->
      let rows = List.map (fun found -> row (Suggestion.Found found)) recents in
      Lwt.return [Row.titled_list [%i18n S.recently] rows]

let%shared results query =
  let near = Bounds.centre (Ocsimap_map.visible ()) in
  match%lwt Search_field.suggest query near with
  | [] -> Lwt.return [Row.note [%i18n S.nothing_found ~query]]
  | _ :: _ as suggestions -> Lwt.return [Row.list (List.map row suggestions)]

let%shared search_page user query =
  let%lwt found =
    Ot.Spinner.with_spinner ~fail:Error_report.view
      (match query with None -> recents () | Some query -> results query)
  in
  Lwt.return
    (Panel.make High ~title:[%i18n S.search]
       ~cap:(Search_cap.make user (field query))
       [found]
    )

(* The slash key opens the search. On many keyboards, it needs Shift. *)
let%client () =
  let is_edited element =
    match Dom_html.tagged element with
    | Input _ | Textarea _ | Select _ -> true
    | _ -> false
  in
  let is_slash event =
    Js.Optdef.case event##.key
      (fun () -> false)
      (fun key -> Js.to_string key = "/")
    && not
         (List.exists Js.to_bool
            [event##.ctrlKey; event##.altKey; event##.metaKey]
         )
  in
  Lwt.async (fun () ->
      Lwt_js_events.keydowns Dom_html.document (fun event _ ->
          let is_writing =
            Js.Opt.case
              Dom_html.document##.activeElement
              (fun () -> false)
              is_edited
          in
          if is_slash event && not is_writing
          then (
            Dom.preventDefault event;
            Link.follow (Link.to_ Search_services.search_service None)
          )
          else Lwt.return_unit
      )
  )
