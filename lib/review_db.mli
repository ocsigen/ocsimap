(** Reviews of the places in the database. *)

open Ocsimap_domain

val find : Osm_id.t -> offset:int -> limit:int -> Review.t list Lwt.t
(** The last one first. *)

val written_by : Os.Types.User.id -> Osm_id.t -> Review.t option Lwt.t
(** What a user says of a place. *)

val publish :
     Os.Types.User.id
  -> Osm_id.t
  -> Review.opinion
  -> daily_limit:int
  -> Review.t option Lwt.t
(** Replaces what the user said of this place, if anything. Does nothing and
    returns [None] if they have given their opinion of as many other places as
    the limit within a day. *)

val delete : Os.Types.User.id -> Osm_id.t -> Review.id option Lwt.t
(** The review that there was. *)
