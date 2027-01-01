open%shared Ocsimap_domain

let%shared place_handler myid_o id () =
  let%lwt (found, save_state), reviews =
    Lwt.both
      (Lwt.both (Place_page.get_place id) (Save_button.get_state (Place id)))
      (Reviews.get id)
  in
  match found with
  | Some (place, details, now) ->
      Ocsimap_container.page myid_o ~subject:[place.position]
        ~markers:[Marker.selected_place place]
        (Place_page.place_page place details now save_state reviews)
  | None -> Lwt.fail Eliom.Common.Eliom_404

let%shared point_handler myid_o position () =
  let position = Lonlat.rounded position in
  let%lwt point, save_state =
    Lwt.both
      (Place_page.get_point position)
      (Save_button.get_state (Point position))
  in
  let point = Map_name.complete point in
  Ocsimap_container.page myid_o ~subject:[position]
    ~markers:[Marker.selected_point point]
    (Place_page.point_page point save_state)
