(** Categories of places. *)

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

val all : t list
(** In the order in which they are shown. *)

val to_string : t -> string
(** For URLs and the database: ["restaurant"]. *)

val of_string : string -> t option
(** The inverse of {!to_string}. *)
