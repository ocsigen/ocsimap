open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%rpc get_place (id : Osm_id.t) :
    (Place.t * Place.details * Opening.moment) option Lwt.t =
  let%lwt found = Place_db.find id in
  Lwt.return
    (Option.map
       (fun (place, details) -> place, details, Opening_view.now ())
       found
    )

let%rpc exists (id : Osm_id.t) : bool Lwt.t = Place_db.exists id

let%rpc get_point myid_o (position : Lonlat.t) : Point.t Lwt.t =
  Point_db.find myid_o position

let%shared fact icon contents =
  li [Icon.view icon; div ~a:[a_class ["ocsimap-fact"]] contents]

let%shared website site =
  Raw.a
    ~a:[a_href (Eliom.Content.Xml.uri_of_string (Website.to_string site))]
    [txt (Website.host site)]

let%shared facts
    ~now {Place.address; _} {Place.opening; website = site; wheelchair} =
  ul
    ~a:[a_class ["ocsimap-facts"]]
    (List.filter_map Fun.id
       [ Option.map
           (fun hours -> fact Clock [Opening_view.make ~now hours])
           opening
       ; Option.map (fun address -> fact Map_pin [txt address]) address
       ; Option.map (fun site -> fact Globe [website site]) site
       ; Option.map
           (fun access -> fact Accessibility [txt (Notation.wheelchair access)])
           wheelchair
       ]
    )

let%shared rating = function
  | None -> span []
  | Some rating -> span [txt " · "; Rating_view.summary rating]

let%shared summary {Place_reviews.place = {category; _}; rating = known; _} =
  [ txt (Notation.category category)
  ; Eliom.Content.Html.R.node (Eliom.Shared.React.S.map [%shared rating] known)
  ]

let%shared directions endpoint =
  Control.link ~emphasis:Primary ~icon:Route [%i18n S.directions]
    (Directions_services.from_here (Some endpoint))

let%shared place_page
    ({Place.id; name; category; _} as place)
    details
    now
    save_state
    ({Reviews.is_wanted; _} as reviews) =
  let reviews = Place_reviews.make place reviews in
  let save_button, _ = Save_button.make (Place id) save_state in
  let cap =
    Cap.titled (Family category)
      ~back:(Link.to_ Search_services.category_service category)
      [h1 [txt name]; p (summary reviews)]
  in
  Panel.make Medium ~title:name ~cap
    [ Control.row [directions (Place id); save_button]
    ; Photo_gallery.make reviews.photos
    ; facts ~now place details
    ; Review_list.make reviews ~is_wanted
    ]

let%shared point_page ({Point.position; address; _} as point) save_state =
  let title = Option.value (Point.known_name point) ~default:[%i18n S.marker] in
  let save_button, is_saved = Save_button.make (Point position) save_state in
  let address = Option.map (fun address -> p [txt address]) address in
  let cap =
    Cap.titled Brand
      ~back:(Link.to_ Os.Services.main_service ())
      (h1 [txt title] :: Option.to_list address)
  in
  Panel.make Medium ~title ~cap
    [ Control.row
        [ directions (Point position)
        ; save_button
        ; Point_name.button point ~is_saved
        ]
    ; ul
        ~a:[a_class ["ocsimap-facts"]]
        [fact Map_pin [txt (Lonlat.to_string position)]]
    ]
