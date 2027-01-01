type t = {centre : Lonlat.t; zoom : float} [@@deriving json]

let to_string {centre; zoom} =
  Printf.sprintf "%s,%.1f" (Lonlat.to_string centre) zoom

let is_valid {centre; zoom} =
  Lonlat.is_valid centre && zoom >= 0. && zoom <= 24.

let of_string string =
  match List.map float_of_string_opt (String.split_on_char ',' string) with
  | [Some lat; Some lon; Some zoom] ->
      let camera = {centre = {lon; lat}; zoom} in
      if is_valid camera then Some camera else None
  | _ -> None

let bounds {centre = {lon; lat}; zoom} =
  let degrees_per_pixel = 360. /. (256. *. (2. ** zoom)) in
  let dlon = 400. *. degrees_per_pixel in
  let dlat = 300. *. degrees_per_pixel *. cos (Lonlat.radians lat) in
  { Bounds.south_west = {lon = lon -. dlon; lat = lat -. dlat}
  ; north_east = {lon = lon +. dlon; lat = lat +. dlat}
  }
