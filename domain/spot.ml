type t = Place of Osm_id.t | Point of Lonlat.t [@@deriving json]

let compare a b =
  match a, b with
  | Place a, Place b -> Osm_id.compare a b
  | Point a, Point b -> Lonlat.compare a b
  | Place _, Point _ -> -1
  | Point _, Place _ -> 1
