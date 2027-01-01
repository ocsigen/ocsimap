(** Reviews that visitors ask a moderator to read. They stay in the page of their
    place until the decision. *)

open%shared Ocsimap_domain

val%client add : Review.id -> Report.reason -> bool Lwt.t
(** Returns [false] if the user has reported too many reviews today. *)

val%shared get : unit -> Report.t list Lwt.t
(** Those that wait for a decision. This function and the next one are for the
    moderators only. *)

val%client settle : Review.id -> Report.id -> Report.decision -> unit Lwt.t
(** The moderator has seen the reports of this review until this one. *)
