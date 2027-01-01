(** Popups that ask for the name and the look of a list of places. They stay
    open as long as the name is refused. *)

open%client Ocsimap_domain

val%client create : (Saved_list.id -> unit Lwt.t) -> unit Lwt.t
(** Then calls the function. *)

val%client change : Saved_list.t -> (unit -> unit Lwt.t) -> unit Lwt.t
(** The same for a list that exists. *)
