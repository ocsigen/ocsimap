(** What the users prefer, in the database. *)

open Ocsimap_domain

val find : Os.Types.User.id -> Preferences.t Lwt.t
(** As {!Preferences.default} for what the user has not chosen. *)

val change : Os.Types.User.id -> Preferences.change -> unit Lwt.t
