(** What visitors say of the places. *)

open%shared Ocsimap_domain

val%shared find : Osm_id.t -> int -> Review.t list Lwt.t
(** The reviews of a place that follow the first ones, whose number is given: the
    last one first, and not all of them. *)
