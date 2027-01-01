type t = float [@@deriving json]

let of_metres metres = metres
let to_metres distance = distance
let compare = Float.compare

type rounded = Metres of int | Kilometres of float

let round metres =
  match 10 * Float.to_int (Float.round (metres /. 10.)) with
  | tens when tens < 1000 -> Metres tens
  | _ -> Kilometres (Float.round (metres /. 100.) /. 10.)
