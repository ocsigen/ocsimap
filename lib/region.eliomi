(** What depends on the region that the application covers. *)

open%shared Ocsimap_domain

val%shared map : string
(** The file of its map: see [Makefile.map]. *)

val%shared camera : Camera.t
(** What the map shows first. *)

val%server timezone : string
(** For the opening hours: ["Europe/Paris"]. *)
