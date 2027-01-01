(** The names that the map gives to places that the database does not have. Only
    the client program knows them, until it stops: nobody can write one in a
    link. *)

open%shared Ocsimap_domain

val%client remember : Lonlat.t -> string -> unit
(** The name of the place touched there. *)

val%shared complete : Point.t -> Point.t
(** With its [map_name], if the user has touched it. *)
