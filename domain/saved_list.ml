type id = int64 [@@deriving json]
type symbol = Heart | Flag | Star | Coffee | Trees | Bicycle [@@deriving json]
type look = {name : string; symbol : symbol; tint : Tint.t} [@@deriving json]
type t = {id : id; look : look; places : Place.t list} [@@deriving json]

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

let characters string =
  let starts_character byte = Char.code byte land 0xC0 <> 0x80 in
  String.fold_left
    (fun count byte -> if starts_character byte then count + 1 else count)
    0 string

let check look =
  let name = String.trim look.name in
  if String.equal name "" || characters name > longest_name
  then None
  else Some {look with name}

let marked lists =
  let places {look; places; _} = List.map (fun place -> look, place) places in
  List.sort_uniq
    (fun (_, a) (_, b) -> Osm_id.compare a.Place.id b.Place.id)
    (List.concat_map places lists)
