type t = Blue | Orange | Green | Violet | Pink [@@deriving json]

let of_userid userid =
  match Int64.rem userid 5L with
  | 0L -> Blue
  | 1L -> Orange
  | 2L -> Green
  | 3L -> Violet
  | _ -> Pink
