type t = {lon : float; lat : float} [@@deriving json]

(* The projection of the map stops before the poles. *)
let is_valid {lon; lat} = Float.abs lon <= 180. && Float.abs lat <= 85.

let compare a b =
  match Float.compare a.lon b.lon with
  | 0 -> Float.compare a.lat b.lat
  | order -> order

let equal a b = compare a b = 0

let rounded {lon; lat} =
  let round degrees = Float.round (degrees *. 1e5) /. 1e5 in
  {lon = round lon; lat = round lat}

(* [%.5f] alone would round 2.277685 the other way. *)
let to_string position =
  let {lon; lat} = rounded position in
  Printf.sprintf "%.5f,%.5f" lat lon

let of_string string =
  match List.map float_of_string_opt (String.split_on_char ',' string) with
  | [Some lat; Some lon] when is_valid {lon; lat} -> Some {lon; lat}
  | _ -> None

let earth_radius = 6_371_000.
let radians degrees = degrees *. Float.pi /. 180.
let degrees radians = radians *. 180. /. Float.pi

let distance a b =
  let mean_lat = radians ((a.lat +. b.lat) /. 2.) in
  let dlon = radians (b.lon -. a.lon) *. cos mean_lat in
  Distance.of_metres
    (earth_radius *. Float.hypot dlon (radians (b.lat -. a.lat)))

let between a b ratio =
  { lon = a.lon +. (ratio *. (b.lon -. a.lon))
  ; lat = a.lat +. (ratio *. (b.lat -. a.lat))
  }

let move ~east ~north {lon; lat} =
  let angle distance = degrees (Distance.to_metres distance /. earth_radius) in
  {lon = lon +. (angle east /. cos (radians lat)); lat = lat +. angle north}
