type id = int64 [@@deriving json]
type symbol = Heart | Flag | Star | Coffee | Trees | Bicycle [@@deriving json]
type look = {name : string; symbol : symbol; tint : Tint.t} [@@deriving json]
type item = Place of Place.t | Point of Point.t [@@deriving json]
type t = {id : id; look : look; items : item list} [@@deriving json]

let symbols = [Heart; Flag; Star; Coffee; Trees; Bicycle]

let string_of_symbol = function
  | Heart -> "heart"
  | Flag -> "flag"
  | Star -> "star"
  | Coffee -> "coffee"
  | Trees -> "trees"
  | Bicycle -> "bicycle"

let symbol_of_string string =
  List.find_opt
    (fun symbol -> String.equal (string_of_symbol symbol) string)
    symbols

let longest_name = 40

let check look =
  let name = String.trim look.name in
  if String.equal name "" || Characters.count name > longest_name
  then None
  else Some {look with name}

let spot = function
  | Place {id; _} -> Spot.Place id
  | Point {position; _} -> Point position

let title = function
  | Place {name; _} -> name
  | Point point -> Point.title point

let marked lists =
  let items {look; items; _} = List.map (fun item -> look, item) items in
  List.sort_uniq
    (fun (_, a) (_, b) -> Spot.compare (spot a) (spot b))
    (List.concat_map items lists)
