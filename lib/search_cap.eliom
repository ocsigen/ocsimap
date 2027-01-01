open%shared Eliom.Content.Html.F

let%shared account user =
  let name, contents =
    match user with
    | None -> [%i18n S.sign_in ~capitalize:true], Icon.view User
    | Some user ->
        ( [%i18n S.account_of ~name:(Os.User.fullname_of_user user)]
        , Avatar.of_user user )
  in
  Link.make
    ~a:[a_class ["ocsimap-account"]; a_aria "label" [name]]
    [contents]
    (Link.to_ Ocsimap_services.settings_service ())

let%shared link () =
  div
    ~a:[a_class ["ocsimap-search"]]
    [ Icon.view Search
    ; Link.make
        ~a:[a_class ["ocsimap-search-field"]]
        [txt [%i18n S.search_placeholder]]
        (Link.to_ Search_services.search_service None)
    ]

let%shared make user field =
  Cap.make Brand
    [ div
        ~a:[a_class ["ocsimap-brand"]]
        [ Milestone.view Route Route
        ; h1 [txt Ocsimap_base.displayed_app_name]
        ; account user
        ]
    ; field
    ]
