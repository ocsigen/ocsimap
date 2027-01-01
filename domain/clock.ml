type t = {hour : int; minute : int} [@@deriving json]

let make hour minute =
  if hour < 0 || hour > 23 || minute < 0 || minute > 59
  then None
  else Some {hour; minute}

let to_minutes {hour; minute} = (60 * hour) + minute
let compare a b = Int.compare (to_minutes a) (to_minutes b)

let of_minutes minutes =
  let minutes = ((minutes mod 1440) + 1440) mod 1440 in
  {hour = minutes / 60; minute = minutes mod 60}

let add time duration =
  of_minutes (to_minutes time + Duration.to_minutes duration)
