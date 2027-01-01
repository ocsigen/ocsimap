open Ocsimap_domain

let pp_rounded ppf = function
  | Distance.Metres metres -> Format.fprintf ppf "%d m" metres
  | Kilometres kilometres -> Format.fprintf ppf "%g km" kilometres

let test_round () =
  let check expected metres =
    Alcotest.(check (testable pp_rounded ( = )))
      (Printf.sprintf "%g" metres)
      expected
      (Distance.round (Distance.of_metres metres))
  in
  check (Metres 0) 4.;
  check (Metres 990) 994.;
  check (Kilometres 1.) 996.;
  check (Kilometres 5.) 5_004.;
  check (Kilometres 1.3) 1_260.

let test_positions () =
  let paris = {Lonlat.lon = 2.; lat = 48.} in
  let north = {Lonlat.lon = 2.; lat = 49.} in
  Alcotest.(check (float 200.))
    "a degree" 111_195.
    (Distance.to_metres (Lonlat.distance paris north))

let suite =
  ( "Distance"
  , [ Alcotest.test_case "rounded" `Quick test_round
    ; Alcotest.test_case "between positions" `Quick test_positions
    ] )
