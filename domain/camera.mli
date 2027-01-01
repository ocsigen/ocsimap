(** What the map shows. *)

type t =
  { centre : Lonlat.t
  ; zoom : float  (** Web Mercator zoom level, for 256 pixel tiles. *)
  }
[@@deriving json]

val to_string : t -> string
(** For URLs: ["48.85340,2.34880,15.5"], with the latitude first. *)

val of_string : string -> t option
(** [None] unless it is a place of the world and a zoom level. *)

val bounds : t -> Bounds.t
(** What a window of usual size shows, for when the real one is not known. *)
