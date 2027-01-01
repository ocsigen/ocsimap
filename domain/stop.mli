(** Ends of an itinerary, with what a page shows of them. *)

type anchor = {position : Lonlat.t; address : string} [@@deriving json]
(** An address of the user. *)

type t =
  | Place of Place.t
  | Point of {position : Lonlat.t; address : string option}
  | Home of anchor
  | Work of anchor
  | Here  (** Where the device is. *)
[@@deriving json]

val position : t -> Lonlat.t option
(** [None] if only the device knows it. *)

val is_private : t -> bool
(** Whether it says something of the life of the user. *)

val endpoint : t -> Endpoint.t
(** How the URLs name it. *)
