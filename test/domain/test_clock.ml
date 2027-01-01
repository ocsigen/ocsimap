open Ocsimap_domain

let clock hour minute = Option.get (Clock.make hour minute)

let check name expected found =
  Alcotest.(check (pair int int)) name expected (found.Clock.hour, found.minute)

let test_make () =
  check "the last minute" (23, 59) (clock 23 59);
  let is_valid hour minute = Option.is_some (Clock.make hour minute) in
  Alcotest.(check bool) "24:00" false (is_valid 24 0);
  Alcotest.(check bool) "9:60" false (is_valid 9 60)

let test_add () =
  let minutes n = Duration.of_seconds (60. *. float n) in
  check "next hour" (10, 5) (Clock.add (clock 9 45) (minutes 20));
  check "after midnight" (0, 30) (Clock.add (clock 23 45) (minutes 45));
  check "before midnight" (23, 0) (Clock.of_minutes (-60))

let suite =
  ( "Clock"
  , [ Alcotest.test_case "valid times" `Quick test_make
    ; Alcotest.test_case "later" `Quick test_add
    ] )
