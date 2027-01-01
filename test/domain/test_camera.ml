open Ocsimap_domain

let test_strings () =
  let check expected string =
    Alcotest.(check (option string))
      string expected
      (Option.map Camera.to_string (Camera.of_string string))
  in
  check (Some "48.85340,2.34880,15.5") "48.8534,2.3488,15.5";
  check None "";
  check None "48.8534,2.3488";
  check None "48.8534,2.3488,x";
  check None "95,2.3488,15.5";
  check None "nan,2.3488,15.5";
  check None "48.8534,2.3488,99"

let test_bounds () =
  let camera = {Camera.centre = {lon = 2.34; lat = 48.856}; zoom = 14.} in
  let ({Bounds.south_west; north_east} as bounds) = Camera.bounds camera in
  Alcotest.(check string)
    "centre" "48.85600,2.34000"
    (Lonlat.to_string (Bounds.centre bounds));
  Alcotest.(check bool)
    "corners" true
    (south_west.lon < north_east.lon && south_west.lat < north_east.lat)

let suite =
  ( "Camera"
  , [ Alcotest.test_case "in URLs" `Quick test_strings
    ; Alcotest.test_case "bounds" `Quick test_bounds
    ] )
