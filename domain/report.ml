type reason = Offensive | Advertising | Personal_data | Off_topic
[@@deriving json]

let reasons = [Offensive; Advertising; Personal_data; Off_topic]

let string_of_reason = function
  | Offensive -> "offensive"
  | Advertising -> "advertising"
  | Personal_data -> "personal_data"
  | Off_topic -> "off_topic"

let reason_of_string string =
  List.find_opt
    (fun reason -> String.equal (string_of_reason reason) string)
    reasons

type id = int64 [@@deriving json]

type t =
  { review : Review.t
  ; place : Osm_id.t
  ; place_name : string
  ; reasons : reason list
  ; last : id
  }
[@@deriving json]

type decision = Keep | Delete [@@deriving json]
