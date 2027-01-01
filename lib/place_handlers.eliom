let%shared place_handler myid_o id () =
  let%lwt (found, save_state), reviews =
    Lwt.both
      (Lwt.both (Place_page.get_place id) (Save_button.get_state id))
      (Reviews.find id 0)
  in
  match found with
  | Some (place, details, now) ->
      Ocsimap_container.page myid_o ~subject:[place.position]
        ~markers:[Marker.selected_place place]
        (Place_page.place_page place details now save_state reviews)
  | None -> Lwt.fail Eliom.Common.Eliom_404

let%shared point_handler myid_o position () =
  let%lwt panel = Place_page.point_page position in
  let label = Marker.Spoken [%i18n S.marker] in
  Ocsimap_container.page myid_o ~subject:[position]
    ~markers:[Marker.milestone Brand Map_pin position ~label ~emphasis:Selected]
    panel
