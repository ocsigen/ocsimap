open%shared Ocsimap_domain

let%shared name = function
  | Stop.Place {name; _} -> name
  | Point {address = Some address; _} -> address
  | Point {address = None; position} -> Lonlat.to_string position
  | Mine {kind; _} -> Notation.address_kind kind
  | Here -> [%i18n S.my_position]

let%shared detail = function
  | Stop.Place {address; _} -> address
  | Mine {address; _} -> Some address
  | Point _ | Here -> None

let%shared icon = function
  | Stop.Place {category; _} -> Icon.of_category category
  | Point _ -> Map_pin
  | Mine {kind; _} -> Icon.of_address_kind kind
  | Here -> Locate

let%shared page = function
  | Stop.Place {id; _} -> Link.to_ Place_services.place_service id
  | Point {position; _} -> Link.to_ Place_services.point_service position
  | Mine _ | Here -> Link.to_ Os.Services.main_service ()
