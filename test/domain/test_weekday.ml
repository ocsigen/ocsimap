open Ocsimap_domain

let test_week () =
  Alcotest.(check bool)
    "from Saturday" true
    (Weekday.from Saturday
    = [Saturday; Sunday; Monday; Tuesday; Wednesday; Thursday; Friday]
    );
  List.iter
    (fun day ->
      Alcotest.(check bool)
        "next, then previous" true
        (Weekday.previous (Weekday.next day) = day)
    )
    Weekday.all

let suite = "Weekday", [Alcotest.test_case "week" `Quick test_week]
