open Ocsimap_domain

let origin = {Lonlat.lon = 2.35; lat = 48.85}

(* From moves in metres, to the east and to the north *)
let route moves =
  let path =
    List.fold_left
      (fun path (east, north) ->
        Lonlat.move ~east:(Distance.of_metres east)
          ~north:(Distance.of_metres north) (List.hd path)
        :: path
      )
      [origin] moves
  in
  let length =
    List.fold_left
      (fun length (east, north) -> length +. Float.hypot east north)
      0. moves
  in
  { Route.duration = Duration.of_seconds length
  ; length = Distance.of_metres length
  ; path = List.rev path
  }

let ride moves = Option.get (Ride.make (route moves))
let metres a b = Distance.to_metres (Lonlat.distance a b)

(* Every 25th of a second *)
let moments ride =
  List.init
    (Float.to_int (25. *. Ride.duration ride) + 1)
    (fun i -> Ride.at ride (float i /. 25.))

let rec pairs = function
  | a :: (b :: _ as moments) -> (a, b) :: pairs moments
  | [_] | [] -> []

(* To the north, then to the east, twice, and back *)
let bends =
  [0., 300.; 300., 0.; 0., 0.; 0., 200.; 400., 0.; -400., 0.; -400., -1.]

let test_nowhere () =
  let is_none moves =
    let route = route moves in
    Option.is_none (Ride.make route) && not (Ride.is_possible route)
  in
  Alcotest.(check bool) "a point" true (is_none []);
  Alcotest.(check bool) "the same point" true (is_none [0., 0.; 0., 0.])

let test_ends () =
  let ride = ride bends in
  let ({Route.path; length; duration} as route) = route bends in
  Alcotest.(check bool) "possible" true (Ride.is_possible route);
  let first = Ride.at ride 0. and last = Ride.at ride (Ride.duration ride) in
  let check_position name expected (moment : Ride.moment) =
    Alcotest.(check (float 0.1)) name 0. (metres expected moment.position);
    Alcotest.(check (float 0.1))
      (name ^ ", seen") 0.
      (metres expected moment.viewpoint.at)
  in
  check_position "starts" (List.hd path) first;
  check_position "arrives" (List.nth path (List.length path - 1)) last;
  let left {Ride.distance_left; _} = Distance.to_metres distance_left in
  Alcotest.(check (float 1.))
    "all is left"
    (Distance.to_metres length)
    (left first);
  Alcotest.(check (float 1.)) "nothing is left" 0. (left last);
  Alcotest.(check int)
    "its real duration"
    (Duration.to_minutes duration)
    (Duration.to_minutes first.time_left);
  check_position "after the end" last.position
    (Ride.at ride (Ride.duration ride +. 10.))

let test_directions () =
  let check name moves bearing =
    let ride = ride [moves] in
    let moment = Ride.at ride (Ride.duration ride /. 2.) in
    let turn = Viewpoint.turn ~from:bearing in
    Alcotest.(check (float 0.5)) name 0. (turn moment.heading);
    Alcotest.(check (float 0.5))
      (name ^ ", seen") 0.
      (turn moment.viewpoint.bearing)
  in
  check "north" (0., 1000.) 0.;
  check "east" (1000., 0.) 90.;
  check "south-west" (-1000., -1000.) 225.

let test_movement () =
  let ride = ride bends in
  List.iter
    (fun ((a : Ride.moment), (b : Ride.moment)) ->
      if metres a.position b.position > 35. /. 25. *. 1.1
      then Alcotest.fail "too fast";
      let turn = Viewpoint.turn ~from:a.viewpoint.bearing b.viewpoint.bearing in
      if Float.abs turn > 2. then Alcotest.failf "turns by %g degrees" turn;
      if Distance.compare b.distance_left a.distance_left > 0
      then Alcotest.fail "goes back"
    )
    (pairs (moments ride));
  let straight = Option.get (Ride.make (route [0., 2000.])) in
  Alcotest.(check bool)
    "slower in the bends" true
    (Ride.duration ride > Ride.duration straight +. 2.)

let test_long () =
  let zoom ride = (Ride.at ride 0.).viewpoint.zoom in
  let short = ride [0., 50.] and far = ride [0., 400_000.] in
  Alcotest.(check bool) "never short" true (Ride.duration short > 10.);
  Alcotest.(check bool) "never long" true (Ride.duration far < 90.);
  Alcotest.(check bool) "from higher" true (zoom far < zoom short)

let test_milestones () =
  let check length expected =
    let ride = ride [0., length] in
    let milestones = Ride.milestones ride in
    let arrival = (Ride.at ride (Ride.duration ride)).position in
    List.iter
      (fun (position, left) ->
        Alcotest.(check (float (0.001 *. length)))
          "is at this distance" (Distance.to_metres left)
          (metres position arrival)
      )
      milestones;
    Alcotest.(check (list (float 0.1)))
      (Printf.sprintf "%g m" length)
      expected
      (List.map (fun (_, left) -> Distance.to_metres left) milestones)
  in
  check 90. [];
  check 250. [100.; 200.];
  check 2100. [500.; 1000.; 1500.; 2000.];
  check 30_000. [5000.; 10_000.; 15_000.; 20_000.; 25_000.]

let suite =
  ( "Ride"
  , [ Alcotest.test_case "nowhere" `Quick test_nowhere
    ; Alcotest.test_case "ends" `Quick test_ends
    ; Alcotest.test_case "directions" `Quick test_directions
    ; Alcotest.test_case "movement" `Quick test_movement
    ; Alcotest.test_case "long" `Quick test_long
    ; Alcotest.test_case "milestones" `Quick test_milestones
    ] )
