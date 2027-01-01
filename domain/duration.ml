type t = int [@@deriving json]

let of_seconds seconds = Int.max 1 (int_of_float (Float.round (seconds /. 60.)))
let to_minutes duration = duration
