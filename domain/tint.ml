type t = Blue | Orange | Green | Violet | Pink [@@deriving json]

let all = [Blue; Orange; Green; Violet; Pink]

let to_string = function
  | Blue -> "blue"
  | Orange -> "orange"
  | Green -> "green"
  | Violet -> "violet"
  | Pink -> "pink"

let of_string string =
  List.find_opt (fun tint -> String.equal (to_string tint) string) all

let of_userid userid =
  match Int64.rem userid 5L with
  | 0L -> Blue
  | 1L -> Orange
  | 2L -> Green
  | 3L -> Violet
  | _ -> Pink
