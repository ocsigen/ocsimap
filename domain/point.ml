type t = {position : Lonlat.t; address : string option} [@@deriving json]

let title {position; address} =
  Option.value address ~default:(Lonlat.to_string position)
