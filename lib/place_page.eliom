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

let%rpc get_address (position : Lonlat.t) : string option Lwt.t =
  Place_db.address_at position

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

let%shared summary {Place.category; rating; _} =
  let category = txt (Notation.category category) in
  match rating with
  | None -> [category]
  | Some rating -> [category; txt " · "; Rating_view.summary rating]

let%shared directions endpoint =
  Control.link ~emphasis:Primary ~icon:Route [%i18n S.directions]
    (Directions_services.from_here (Some endpoint))

let%shared place_page
    ({Place.id; name; category; _} as place) details now save_state reviews =
  let cap =
    Cap.titled (Family category)
      ~back:(Link.to_ Search_services.category_service category)
      [h1 [txt name]; p (summary place)]
  in
  Panel.make Medium ~title:name ~cap
    [ Control.row [directions (Place id); Save_button.make id save_state]
    ; facts ~now place details
    ; Review_list.make id reviews
    ]

let%shared address position =
  let%lwt address = get_address position in
  Lwt.return (List.map (fun address -> p [txt address]) (Option.to_list address))

let%shared point_page position =
  let title = [%i18n S.marker] in
  let%lwt address =
    Ot.Spinner.with_spinner ~fail:Error_report.view (address position)
  in
  let cap =
    Cap.titled Brand
      ~back:(Link.to_ Os.Services.main_service ())
      [h1 [txt title]; address]
  in
  Lwt.return
    (Panel.make Medium ~title ~cap
       [ Control.row [directions (Point position)]
       ; ul
           ~a:[a_class ["ocsimap-facts"]]
           [fact Map_pin [txt (Lonlat.to_string position)]]
       ]
    )
