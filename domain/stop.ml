type t =
  | Place of Place.t
  | Point of {position : Lonlat.t; address : string option}
  | Mine of User_address.t
  | Here
[@@deriving json]

let position = function
  | Place {position; _} | Point {position; _} | Mine {position; _} ->
      Some position
  | Here -> None

let is_private = function Mine _ | Here -> true | Place _ | Point _ -> false

let endpoint = function
  | Place {id; _} -> Endpoint.Place id
  | Point {position; _} -> Point position
  | Mine {kind; _} -> Mine kind
  | Here -> Here
