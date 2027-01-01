(** Ends of an itinerary, with what a page shows of them. *)

type t =
  | Place of Place.t
  | Point of {position : Lonlat.t; address : string option}
  | Mine of User_address.t  (** Of the user connected. *)
  | Here  (** Where the device is. *)
[@@deriving json]

val position : t -> Lonlat.t option
(** [None] if only the device knows it. *)

val is_private : t -> bool
(** Whether it says something of the life of the user. *)

val endpoint : t -> Endpoint.t
(** How the URLs name it. *)
