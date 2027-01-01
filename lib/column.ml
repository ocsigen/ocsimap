let decode what of_column value =
  match of_column value with
  | Some value -> value
  | None -> failwith (Printf.sprintf "Unknown %s in the database" what)

let instant (date, zone) = CalendarLib.(Calendar.convert date zone Time_Zone.UTC)
