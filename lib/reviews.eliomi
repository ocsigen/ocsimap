(** What visitors say of the places. *)

open%shared Ocsimap_domain

type%shared state =
  { last : Review.t list
  ; mine : Review.t option
  ; is_wanted : bool
        (** Whether the user has just signed in to write a review. *)
  }

val%shared get : Osm_id.t -> state Lwt.t
(** {!Review_news.follow} then gives what happens afterwards. *)

val%client find : Osm_id.t -> int -> Review.t list Lwt.t
(** The reviews of a place that follow the first ones, whose number is given: the
    last one first, and not all of them. *)

val%client publish : Osm_id.t -> Review.opinion -> Review.news option Lwt.t
(** The user has a single review of a place: this one. [None] if it is
    refused: they have written too many of them today, or {!Review.check} refuses
    it, or they have not given their name. *)

val%client delete : Osm_id.t -> Review.news option Lwt.t
(** Deletes that of the user. [None] if there was none. *)
