type t = Walking | Cycling | Driving [@@deriving json]

let all = [Walking; Cycling; Driving]

let to_string = function
  | Walking -> "walking"
  | Cycling -> "cycling"
  | Driving -> "driving"

let of_string string =
  List.find_opt (fun mode -> String.equal (to_string mode) string) all
