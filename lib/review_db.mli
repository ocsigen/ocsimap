(** Reviews of the places in the database. *)

open Ocsimap_domain

val find : Osm_id.t -> offset:int -> limit:int -> Review.t list Lwt.t
(** The last one first. *)
