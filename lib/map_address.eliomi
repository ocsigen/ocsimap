(** What the map shows, in the address of the pages. *)

open%shared Ocsimap_domain

val%shared camera : unit -> Camera.t option
(** [None] if the address does not say it. *)

val%client write : Camera.t -> unit
(** Changes the address of the page displayed, without adding it to the history.
*)
