open%shared Ocsimap_domain

let%shared with_map_name = function
  | Stop.Point point -> Stop.Point (Map_name.complete point)
  | (Place _ | Mine _ | Here) as stop -> stop

let%shared find_stop = function
  | None -> Lwt.return_none
  | Some endpoint ->
      let%lwt stop = Stops.find endpoint in
      Lwt.return (Option.map with_map_name stop)

let%shared directions_handler myid_o (origin, (destination, profile)) () =
  let%lwt {Preferences.mode; _} = User_preferences.get () in
  let profile = Option.value profile ~default:(Route_profile.of_mode mode) in
  let request = {Directions_services.origin; destination; profile} in
  let ask_for side other =
    let%lwt panel, touch = Stop_page.make side request other in
    (* The map may still show the way from home. *)
    Ocsimap_container.page myid_o ~privacy:Private ~touch panel
  in
  let%lwt origin, destination =
    Lwt.both (find_stop origin) (find_stop destination)
  in
  match origin, destination with
  | origin, None -> ask_for Destination origin
  | None, Some _ -> ask_for Origin destination
  | Some origin, Some destination ->
      let panel, touch = Directions_page.make request ~origin ~destination in
      let stops = [origin; destination] in
      let privacy =
        if List.exists Stop.is_private stops
        then Ocsimap_map.Private
        else Public
      in
      Ocsimap_container.page myid_o ~privacy ~touch
        ~subject:(List.filter_map Stop.position stops)
        ~markers:
          (Marker.ends ~origin ~destination
             (Stop.position origin, Stop.position destination)
          )
        panel
