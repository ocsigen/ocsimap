open Ocsimap_domain

let pp_clock ppf {Clock.hour; minute} = Format.fprintf ppf "%d:%02d" hour minute

let weekday = function
  | Weekday.Monday -> "Monday"
  | Tuesday -> "Tuesday"
  | Wednesday -> "Wednesday"
  | Thursday -> "Thursday"
  | Friday -> "Friday"
  | Saturday -> "Saturday"
  | Sunday -> "Sunday"

let pp_status ppf = function
  | Opening.Always_open -> Format.pp_print_string ppf "always open"
  | Open {closes} -> Format.fprintf ppf "open until %a" pp_clock closes
  | Closed None -> Format.pp_print_string ppf "closed"
  | Closed (Some (Today time)) ->
      Format.fprintf ppf "closed until %a" pp_clock time
  | Closed (Some (On (day, time))) ->
      Format.fprintf ppf "closed until %s, %a" (weekday day) pp_clock time

let clock hour minute =
  match Clock.make hour minute with
  | Some clock -> clock
  | None -> Alcotest.failf "%d:%d" hour minute

let status tag day hour minute =
  Option.map
    (fun opening -> Opening.status opening {day; time = clock hour minute})
    (Opening.of_string tag)

let check_status = Alcotest.(check (option (testable pp_status ( = ))))

let test_week () =
  let status =
    status "Mo-Fr 09:00-12:30, 14:00-19:00; Sa 10:00-18:00; PH off"
  in
  let open_until hour minute =
    Some (Opening.Open {closes = clock hour minute})
  in
  let closed_until next = Some (Opening.Closed (Some next)) in
  check_status "morning" (open_until 12 30) (status Monday 9 0);
  check_status "lunch" (closed_until (Today (clock 14 0))) (status Monday 12 30);
  check_status "evening"
    (closed_until (On (Saturday, clock 10 0)))
    (status Friday 19 0);
  check_status "sunday"
    (closed_until (On (Monday, clock 9 0)))
    (status Sunday 12 0)

let test_nights () =
  let bar = status "Fr,Sa 18:00-02:00" in
  let closes = clock 2 0 in
  check_status "before midnight"
    (Some (Opening.Open {closes}))
    (bar Saturday 23 0);
  check_status "after midnight" (Some (Opening.Open {closes})) (bar Sunday 1 59);
  check_status "closed until next week"
    (Some (Opening.Closed (Some (On (Friday, clock 18 0)))))
    (bar Sunday 2 0);
  check_status "but for some dates"
    (Some (Opening.Open {closes = clock 18 15}))
    (status "Jan 1,May 1 off; Dec 25 off; Tu-Su 09:30-18:15" Tuesday 10 0);
  check_status "depends on the season" None
    (status "May-Sep 09:30-18:15" Tuesday 10 0);
  check_status "the hours of every day are first" None
    (status "18:30-22:30, Mo-Sa 11:00-14:30" Sunday 19 0);
  check_status "always, day by day" (Some Opening.Always_open)
    (status "Mo-Su 00:00-24:00" Monday 3 0);
  check_status "goes on after midnight"
    (Some (Opening.Open {closes = clock 4 0}))
    (status "Fr 00:00-24:00; Sa 00:00-04:00" Friday 12 0);
  check_status "always" (Some Opening.Always_open) (status "24/7" Monday 3 0)

let test_unknown_hours () =
  let check tag = check_status tag None (status tag Monday 12 0) in
  List.iter check
    [ ""
    ; "off"
    ; "sunrise-sunset"
    ; "Apr-Oct: Mo-Su 10:00-18:00"
    ; "Mo-Fr 09:00+"
    ; "Mo-Fr 9h-18h"
    ; "Mo 25:61-26:00"
    ]

let suite =
  ( "Opening"
  , [ Alcotest.test_case "week" `Quick test_week
    ; Alcotest.test_case "nights" `Quick test_nights
    ; Alcotest.test_case "not understood" `Quick test_unknown_hours
    ] )
