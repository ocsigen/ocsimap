open%shared Ocsimap_domain

let%shared address_link {User_address.kind; _} =
  Control.link
    ~icon:(Icon.of_address_kind kind)
    (Notation.address_kind kind)
    (Directions_services.link_to (Mine kind))

let%shared addresses () =
  match%lwt Stops.my_addresses () with
  | [] -> Lwt.return_nil
  | _ :: _ as addresses ->
      Lwt.return [Control.row (List.map address_link addresses)]

let%shared addresses_of = function
  | None -> Lwt.return_nil
  | Some _ ->
      let%lwt addresses =
        Ot.Spinner.with_spinner ~fail:Error_report.view (addresses ())
      in
      Lwt.return [addresses]

let%shared directions =
  {Directions_services.origin = Some Here; destination = None; profile = Walking}

let%shared page user =
  let%lwt addresses = addresses_of user in
  Lwt.return
    (Panel.make Low ~title:[%i18n S.explore]
       ~cap:(Search_cap.make user (Search_cap.link ()))
       (addresses
       @ [ Categories.make ()
         ; Control.row
             [ Control.link ~icon:Route [%i18n S.itinerary]
                 (Directions_services.link directions)
             ; Control.link ~icon:Bookmark [%i18n S.my_places]
                 (Link.to_ Saved_services.saved_service ())
             ]
         ]
       )
    )
