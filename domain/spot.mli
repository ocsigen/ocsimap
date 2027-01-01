(** What has its own page on the map, and can be saved in a list. *)

type t = Place of Osm_id.t | Point of Lonlat.t [@@deriving json]

val compare : t -> t -> int
(** Any total order. *)
