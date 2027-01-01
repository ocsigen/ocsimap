open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared icon = function
  | Suggestion.Category category | Found {kind = Place (_, category); _} ->
      Icon.of_category category
  | Found {kind = Street | Address | Town; _} -> Map_pin

let%shared name = function
  | Suggestion.Category category -> Notation.category ~many:true category
  | Found {name; _} -> name

let%shared detail = function
  | Suggestion.Category _ -> [%i18n S.kind_category]
  | Found {kind; area; _} ->
      String.concat " · " (Notation.suggestion_kind kind :: Option.to_list area)

let%shared highlighted query name =
  match Option.bind query (fun query -> Suggestion.highlight ~query name) with
  | Some {before; matching; after} ->
      [txt before; mark [txt matching]; txt after]
  | None -> [txt name]

let%shared contents ?query suggestion =
  [ Icon.view (icon suggestion)
  ; Row.text
      ~title:(highlighted query (name suggestion))
      ~detail:[txt (detail suggestion)]
  ]

let%shared row ~destination suggestion =
  Row.link
    (Icon.view (icon suggestion))
    ~title:[txt (name suggestion)]
    ~detail:[txt (detail suggestion)]
    (destination suggestion)
