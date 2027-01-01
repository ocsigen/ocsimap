type t =
  | Place of Osm_id.t
  | Point of Lonlat.t
  | Mine of User_address.kind
  | Here
[@@deriving json]

let to_string = function
  | Place id -> Osm_id.to_string id
  | Point position -> Lonlat.to_string position
  | Mine kind -> User_address.string_of_kind kind
  | Here -> "here"

let of_string = function
  | "here" -> Some Here
  | string ->
      let read of_string make = Option.map make (of_string string) in
      List.find_map Fun.id
        [ read User_address.kind_of_string (fun kind -> Mine kind)
        ; read Osm_id.of_string (fun id -> Place id)
        ; read Lonlat.of_string (fun position -> Point position)
        ]
