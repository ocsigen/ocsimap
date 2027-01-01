(** What the user has found before, until the end of the session: signing in or
    out forgets it. *)

open%shared Ocsimap_domain

val%shared get : unit -> Suggestion.found list Lwt.t
(** The five last ones, the last one first. *)

val%shared add : Suggestion.found -> unit Lwt.t
(** It becomes the last one. *)
