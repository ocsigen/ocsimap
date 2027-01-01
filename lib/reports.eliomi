(** Reviews that visitors ask a moderator to read. They stay in the page of their
    place until the decision. *)

open%client Ocsimap_domain

val%client add : Review.id -> Report.reason -> bool Lwt.t
(** Returns [false] if the user has reported too many reviews today. *)
