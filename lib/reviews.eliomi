(** What visitors say of the places. *)

open%shared Ocsimap_domain

type%shared state =
  { last : Review.t list
  ; mine : Review.t option
  ; photos : Photo.t list  (** The last ones, of all the reviews. *)
  ; is_wanted : bool
        (** Whether the user has just signed in to write a review. *)
  }

val%shared get : Osm_id.t -> state Lwt.t
(** {!Review_news.follow} then gives what happens afterwards. *)

val%client find : Osm_id.t -> int -> Review.t list Lwt.t
(** The reviews of a place that follow the first ones, whose number is given: the
    last one first, and not all of them. *)

val%client publish :
  Osm_id.t -> Review.opinion -> string list -> Review.news option Lwt.t
(** The user has a single review of a place: this one, with those of its photos
    whose files are given. [None] if it is refused: they have written too many of
    them today, or {!Review.check} refuses it, or they have not given their
    name. *)

val%client delete : Osm_id.t -> Review.news option Lwt.t
(** Deletes that of the user. [None] if there was none. *)

val%server delete_of_anybody : Review.id -> unit Lwt.t
(** For the moderators. *)

val%server tell_deletion : Osm_id.t * Review.id -> unit Lwt.t
(** Takes a review that does not exist any more off the pages that show it. An
    error is only logged. *)

val%client add_photo :
  Osm_id.t -> Js_of_ocaml.File.file Js_of_ocaml.Js.t -> Review.news option Lwt.t
(** Joins a picture to the review of the user. [None] if it is not one that the
    server can read, or if the review already has {!Review.most_photos}. *)
