open Ocsimap_domain

type tags = (string * string) list

let category (tags : tags) : Category.t option =
  let has (key, value) = List.assoc_opt key tags = Some value in
  let categories =
    [ ("tourism", "museum"), Category.Museum
    ; ("railway", "station"), Station
    ; ("railway", "halt"), Station
    ; ("leisure", "park"), Park
    ; ("leisure", "garden"), Park
    ; ("tourism", "hotel"), Hotel
    ; ("tourism", "hostel"), Hotel
    ; ("amenity", "pharmacy"), Pharmacy
    ; ("shop", "bakery"), Bakery
    ; ("amenity", "restaurant"), Restaurant
    ; ("amenity", "fast_food"), Restaurant
    ; ("amenity", "cafe"), Cafe
    ]
  in
  List.find_map
    (fun (tag, category) -> if has tag then Some category else None)
    categories

let is_public tags =
  match List.assoc_opt "access" tags with
  | Some ("private" | "no") -> false
  | Some _ | None -> true

(* A famous place has its name in many languages: a hundred for the Louvre. *)
let importance tags =
  let languages =
    List.length
      (List.filter (fun (key, _) -> String.starts_with ~prefix:"name:" key) tags)
  in
  let known = if List.mem_assoc "wikidata" tags then 2 else 0 in
  Float.min 1. (log (float (1 + known + languages)) /. log 100.)

let address tags =
  let tag key = List.assoc_opt ("addr:" ^ key) tags in
  match tag "housenumber", tag "street", tag "postcode", tag "city" with
  | Some number, Some street, Some postcode, Some city ->
      let street = String.uncapitalize_ascii street in
      Some (Printf.sprintf "%s %s, %s %s" number street postcode city)
  | _ -> None

let first_of keys tags = List.find_map (fun key -> List.assoc_opt key tags) keys

let rec positions : Yojson.Safe.t -> Lonlat.t list = function
  | `List [((`Float _ | `Int _) as lon); ((`Float _ | `Int _) as lat)] ->
      [Yojson.Safe.Util.{lon = to_number lon; lat = to_number lat}]
  | `List items -> List.concat_map positions items
  | _ -> []

(* The middle of the rectangle around the place. *)
let centre positions =
  match positions with
  | [] -> None
  | first :: _ ->
      let extend (low, high) x = Float.min low x, Float.max high x in
      let middle coordinate =
        let start = coordinate first in
        let low, high =
          List.fold_left
            (fun range position -> extend range (coordinate position))
            (start, start) positions
        in
        (low +. high) /. 2.
      in
      Some
        { Lonlat.lon = middle (fun {Lonlat.lon; _} -> lon)
        ; lat = middle (fun {Lonlat.lat; _} -> lat)
        }

(* Osmium numbers the areas: twice the way, or twice the relation plus one. *)
let osm_id string =
  let of_area area =
    let element = if Int64.rem area 2L = 0L then Osm_id.Way else Relation in
    {Osm_id.element; id = Int64.div area 2L}
  in
  match String.cut_first 1 string with
  | "a", area -> Option.map of_area (Int64.of_string_opt area)
  | _ -> Osm_id.of_string string

let field = function
  | None -> "\\N"
  | Some text ->
      String.map (function '\t' | '\n' | '\r' -> ' ' | c -> c) text
      |> String.replace_all ~sub:"\\" ~by:"\\\\"

let to_copy feature =
  let open Yojson.Safe.Util in
  let tags =
    List.filter_map
      (fun (key, value) -> Option.map (fun v -> key, v) (to_string_option value))
      (to_assoc (member "properties" feature))
  in
  let position =
    centre (positions (feature |> member "geometry" |> member "coordinates"))
  in
  match
    ( osm_id (to_string (member "id" feature))
    , List.assoc_opt "name" tags
    , category tags
    , position )
  with
  | Some id, Some name, Some category, Some {lon; lat} when is_public tags ->
      let fields =
        [ Some (Osm_id.to_string id)
        ; Some name
        ; Some (Category.to_string category)
        ; Some (Printf.sprintf "%.7f" lon)
        ; Some (Printf.sprintf "%.7f" lat)
        ; address tags
        ; List.assoc_opt "opening_hours" tags
        ; first_of ["website"; "contact:website"] tags
        ; List.assoc_opt "wheelchair" tags
        ; Some (Printf.sprintf "%.3f" (importance tags))
        ]
      in
      Some (String.concat "\t" (List.map field fields))
  | _ -> None
