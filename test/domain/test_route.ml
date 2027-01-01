open Ocsimap_domain

let route path =
  { Route.duration = Duration.of_seconds 60.
  ; length = Distance.of_metres 100.
  ; path
  }

let test_middle () =
  let position lat = {Lonlat.lon = 2.; lat} in
  let middle lats =
    Option.map Lonlat.to_string
      (Route.middle ~others:[] (route (List.map position lats)))
  in
  let check = Alcotest.(check (option string)) in
  check "no path" None (middle []);
  check "does not move" (Some "48.00000,2.00000") (middle [48.; 48.]);
  check "many points" (Some "48.50000,2.00000")
    (middle (List.init 200_001 (fun i -> 48. +. (float i /. 200_000.))));
  check "on a step" (Some "48.20000,2.00000") (middle [48.; 48.1; 48.4]);
  let apart_from others lats =
    let route lats = route (List.map position lats) in
    Option.map Lonlat.to_string
      (Route.middle ~others:(List.map route others) (route lats))
  in
  check "its own part" (Some "48.20000,2.00000")
    (apart_from [[48.; 48.1; 49.; 48.3; 48.9]] [48.; 48.1; 48.2; 48.3; 48.9]);
  check "its longest own part" (Some "48.70000,2.00000")
    (apart_from
       [[48.; 48.2; 48.3; 49.]; [48.4; 48.3]]
       [48.; 48.1; 48.2; 48.3; 48.4; 48.5; 48.8; 49.]
    );
  check "a shortcut" (Some "48.25000,2.00000")
    (apart_from [[48.; 48.1; 48.2; 48.4; 49.]] [48.; 48.1; 48.4; 49.]);
  check "no part of its own" (Some "48.20000,2.00000")
    (apart_from [[48.; 48.1; 48.4; 49.]] [48.; 48.1; 48.4])

let suite = "Route", [Alcotest.test_case "middle" `Quick test_middle]
