(** Rectangles of the map. *)

type t = {south_west : Lonlat.t; north_east : Lonlat.t} [@@deriving json]

val equal : t -> t -> bool
(** Without any tolerance. *)

val centre : t -> Lonlat.t

val around : Lonlat.t -> Distance.t -> t
(** The square whose sides are at this distance from its centre. *)
