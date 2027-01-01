(** Where an itinerary starts or ends, as its URL says it. *)

type t =
  | Place of Osm_id.t
  | Point of Lonlat.t
  | Mine of User_address.kind  (** Of the user connected. *)
  | Here  (** Where the device is. *)
[@@deriving json]

val to_string : t -> string
(** ["w56640163"], ["48.85066,2.34374"], ["home"], ["work"] or ["here"]. *)

val of_string : string -> t option
