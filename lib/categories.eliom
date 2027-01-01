open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared link category =
  li
    [ Link.make
        [ Milestone.view (Family category) (Icon.of_category category)
        ; span [txt (Notation.category ~many:true category)]
        ]
        (Link.to_ Search_services.category_service category)
    ]

let%shared make () =
  nav
    ~a:[a_class ["ocsimap-categories"]; a_aria "label" [[%i18n S.categories]]]
    [ul (List.map link Category.all)]
