type t =
  | Restaurant
  | Cafe
  | Bakery
  | Pharmacy
  | Museum
  | Park
  | Hotel
  | Station
[@@deriving json]

let all = [Restaurant; Cafe; Bakery; Pharmacy; Museum; Park; Hotel; Station]

let to_string = function
  | Restaurant -> "restaurant"
  | Cafe -> "cafe"
  | Bakery -> "bakery"
  | Pharmacy -> "pharmacy"
  | Museum -> "museum"
  | Park -> "park"
  | Hotel -> "hotel"
  | Station -> "station"

let of_string string =
  List.find_opt (fun category -> String.equal (to_string category) string) all
