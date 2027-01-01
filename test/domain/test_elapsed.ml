open Ocsimap_domain

let test_units () =
  let check expected days =
    Alcotest.(check bool)
      (Printf.sprintf "%d days" days)
      true
      (Elapsed.of_days days = expected)
  in
  check Today (-1);
  check Today 0;
  check (Days 6) 6;
  check (Weeks 1) 7;
  check (Weeks 4) 29;
  check (Months 1) 30;
  check (Months 12) 364;
  check (Years 1) 365;
  check (Years 2) 800

let suite = "Elapsed", [Alcotest.test_case "units" `Quick test_units]
