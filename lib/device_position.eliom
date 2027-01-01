open%client Js_of_ocaml
open%client Ocsimap_domain

let%client location (position : Geolocation.position Js.t) =
  let coords = position##.coords in
  { Location.position =
      {lon = Js.to_float coords##.longitude; lat = Js.to_float coords##.latitude}
  ; margin = Distance.of_metres (Js.to_float coords##.accuracy)
  }

let%client get () =
  if Geolocation.is_supported ()
  then (
    let options = Geolocation.empty_position_options () in
    options##.enableHighAccuracy := true;
    options##.timeout := 15_000;
    let position, answer = Lwt.task () in
    Geolocation.geolocation##getCurrentPosition
      (Js.wrap_callback (fun position ->
           Lwt.wakeup answer (Some (location position))
       )
      )
      (Js.wrap_callback (fun _ -> Lwt.wakeup answer None))
      options;
    position
  )
  else Lwt.return_none
