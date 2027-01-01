type anchor = {position : Lonlat.t; address : string} [@@deriving json]

type t =
  | Place of Place.t
  | Point of {position : Lonlat.t; address : string option}
  | Home of anchor
  | Work of anchor
  | Here
[@@deriving json]

let position = function
  | Place {position; _}
  | Point {position; _}
  | Home {position; _}
  | Work {position; _} ->
      Some position
  | Here -> None

let is_private = function
  | Home _ | Work _ | Here -> true
  | Place _ | Point _ -> false

let endpoint = function
  | Place {id; _} -> Endpoint.Place id
  | Point {position; _} -> Point position
  | Home _ -> Home
  | Work _ -> Work
  | Here -> Here
