type t = Place of Osm_id.t | Point of Lonlat.t | Home | Work | Here
[@@deriving json]

let to_string = function
  | Place id -> Osm_id.to_string id
  | Point position -> Lonlat.to_string position
  | Home -> "home"
  | Work -> "work"
  | Here -> "here"

let of_string = function
  | "home" -> Some Home
  | "work" -> Some Work
  | "here" -> Some Here
  | string -> (
    match Osm_id.of_string string with
    | Some id -> Some (Place id)
    | None ->
        Option.map (fun position -> Point position) (Lonlat.of_string string)
  )
