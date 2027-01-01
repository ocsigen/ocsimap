type cycling_style = Fast | Balanced | Quiet [@@deriving json]
type t = Walking | Cycling of cycling_style | Driving [@@deriving json]

let cycling_styles = [Fast; Balanced; Quiet]

let mode : t -> Travel_mode.t = function
  | Walking -> Walking
  | Cycling _ -> Cycling
  | Driving -> Driving

let of_mode : Travel_mode.t -> t = function
  | Walking -> Walking
  | Cycling -> Cycling Balanced
  | Driving -> Driving

let all =
  (Walking :: List.map (fun style -> Cycling style) cycling_styles) @ [Driving]

let to_string = function
  | Walking -> "walking"
  | Cycling Balanced -> "cycling"
  | Cycling Fast -> "cycling-fast"
  | Cycling Quiet -> "cycling-quiet"
  | Driving -> "driving"

let of_string string =
  List.find_opt (fun profile -> to_string profile = string) all
