(** Geographic coordinates (WGS 84), in degrees. *)

type t = {lon : float; lat : float} [@@deriving json]

val is_valid : t -> bool
(** Whether the map can show it: it is a place of the world, not too near a
    pole. *)

val equal : t -> t -> bool

val compare : t -> t -> int
(** Any total order. *)

val to_string : t -> string
(** For URLs: ["48.85340,2.34880"], with the latitude first. *)

val of_string : string -> t option
(** [None] unless it is valid. *)

val rounded : t -> t
(** To about one metre, as {!to_string} writes it: the database knows a point of
    the map by this position. *)

val radians : float -> float
(** From degrees. *)

val distance : t -> t -> Distance.t
(** In a straight line, for places of the same region. *)

val between : t -> t -> float -> t
(** [between a b ratio] is at this part of the way from [a], for 0, to [b], for
    1. In the same region too. *)

val move : east:Distance.t -> north:Distance.t -> t -> t
(** In the same region too. *)
