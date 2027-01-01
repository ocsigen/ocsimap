open%client Js_of_ocaml

let%client lonlat (position : Geolocation.position Js.t) =
  let coords = position##.coords in
  { Ocsimap_domain.Lonlat.lon = Js.to_float coords##.longitude
  ; lat = Js.to_float coords##.latitude
  }

let%client get () =
  if Geolocation.is_supported ()
  then (
    let options = Geolocation.empty_position_options () in
    options##.timeout := 15_000;
    let position, answer = Lwt.task () in
    Geolocation.geolocation##getCurrentPosition
      (Js.wrap_callback (fun position ->
           Lwt.wakeup answer (Some (lonlat position))
       )
      )
      (Js.wrap_callback (fun _ -> Lwt.wakeup answer None))
      options;
    position
  )
  else Lwt.return_none
