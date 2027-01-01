open Ocsimap_domain

let paris = {Lonlat.lon = 2.; lat = 48.}

let located metres =
  {Location.position = paris; margin = Distance.of_metres metres}

let test_rough () =
  let check expected metres =
    Alcotest.(check bool)
      (Printf.sprintf "%g m" metres)
      expected
      (Location.is_rough (located metres))
  in
  check false 0.; check false 50.; check true 5_000.

let test_bounds () =
  let bounds = Location.bounds (located 5_000.) in
  let check side corner =
    Alcotest.(check (float 10.))
      side 5_000.
      (Distance.to_metres (Lonlat.distance paris corner))
  in
  check "north" {paris with lat = bounds.north_east.lat};
  check "east" {paris with lon = bounds.north_east.lon};
  check "south" {paris with lat = bounds.south_west.lat};
  check "west" {paris with lon = bounds.south_west.lon}

let suite =
  ( "Location"
  , [ Alcotest.test_case "rough" `Quick test_rough
    ; Alcotest.test_case "bounds" `Quick test_bounds
    ] )
