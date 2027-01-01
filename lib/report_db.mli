(** Reported reviews in the database. *)

open Ocsimap_domain

val add :
     Os.Types.User.id
  -> Review.id
  -> Report.reason
  -> daily_limit:int
  -> bool Lwt.t
(** Only the last reason of a user is kept, and nobody can report their own
    review. Does nothing and returns [false] if the user has reported as many
    reviews as the limit within a day. *)

val find : limit:int -> Report.t list Lwt.t
(** The reviews that wait for a decision, the first one reported first. *)

val forget : Review.id -> until:Report.id -> unit Lwt.t
(** Forgets the reports of a review, until this one. *)
