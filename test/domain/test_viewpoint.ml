open Ocsimap_domain

let near = Alcotest.float 1e-6

let test_turn () =
  let check from direction degrees =
    Alcotest.check near
      (Printf.sprintf "%g to %g" from direction)
      degrees
      (Viewpoint.turn ~from direction)
  in
  check 10. 50. 40.;
  check 350. 10. 20.;
  check 10. 350. (-20.);
  check (-170.) 170. (-20.);
  check 725. 0. (-5.)

let start =
  { Viewpoint.at = {lon = 2.; lat = 48.}
  ; height = 0.5
  ; zoom = 12.
  ; bearing = 350.
  ; pitch = 0.
  }

let goal =
  { Viewpoint.at = {lon = 3.; lat = 49.}
  ; height = 0.3
  ; zoom = 18.
  ; bearing = 30.
  ; pitch = 60.
  }

let test_between () =
  let check name (expected : Viewpoint.t) (viewpoint : Viewpoint.t) =
    let check what = Alcotest.check near (name ^ ": " ^ what) in
    check "lon" expected.at.lon viewpoint.at.lon;
    check "lat" expected.at.lat viewpoint.at.lat;
    check "height" expected.height viewpoint.height;
    check "zoom" expected.zoom viewpoint.zoom;
    check "pitch" expected.pitch viewpoint.pitch;
    check "bearing" 0. (Viewpoint.turn ~from:expected.bearing viewpoint.bearing)
  in
  check "start" start (Viewpoint.between start goal 0.);
  check "goal" goal (Viewpoint.between start goal 1.);
  check "back" start (Viewpoint.between goal start 1.);
  let middle = Viewpoint.between start goal 0.5 in
  Alcotest.check near "turns the short way" 370. middle.bearing;
  (* A quarter of the way on the screen, where the ground is eight times larger
     than at the start. *)
  Alcotest.check near "almost there" (3. -. (0.25 /. 8.)) middle.at.lon;
  let back = Viewpoint.between goal start 0.5 in
  Alcotest.check near "the same way back" middle.at.lon back.at.lon

let test_flight () =
  let seconds = Viewpoint.flight in
  Alcotest.check near "nothing changes" 0. (seconds goal goal);
  Alcotest.(check bool)
    "longer from higher" true
    (seconds start goal > seconds {start with zoom = 17.} goal);
  Alcotest.check near "both ways" (seconds start goal) (seconds goal start)

let suite =
  ( "Viewpoint"
  , [ Alcotest.test_case "turn" `Quick test_turn
    ; Alcotest.test_case "between" `Quick test_between
    ; Alcotest.test_case "flight" `Quick test_flight
    ] )
