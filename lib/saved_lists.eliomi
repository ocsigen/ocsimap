(** The lists of places of the user connected. *)

open%shared Ocsimap_domain

val%shared get : unit -> Saved_list.t list Lwt.t
(** The oldest first. A user who has none gets two of them, to start with. *)

val%shared create : Saved_list.look -> Saved_list.id option Lwt.t
(** [None] if the name is not correct, or if it is that of another list. *)

val%shared change : Saved_list.id -> Saved_list.look -> bool Lwt.t
(** [false] for the same reasons, or if the list does not exist. *)

val%shared delete : Saved_list.id -> unit Lwt.t

val%shared add : Saved_list.id -> Osm_id.t -> unit Lwt.t
(** Fails if the list or the place does not exist. *)

val%shared remove : Saved_list.id -> Osm_id.t -> unit Lwt.t
