open Ocsimap_domain

let test_minutes () =
  let check expected seconds =
    Alcotest.(check int)
      (Printf.sprintf "%g s" seconds)
      expected
      (Duration.to_minutes (Duration.of_seconds seconds))
  in
  check 1 0.; check 1 89.; check 2 91.

let suite = "Duration", [Alcotest.test_case "minutes" `Quick test_minutes]
