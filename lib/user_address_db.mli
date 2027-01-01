(** The home and the work of the users in the database. *)

open Ocsimap_domain

type t = {home : Stop.anchor option; work : Stop.anchor option}
(** [None] for what the user has not given. *)

val find : Os.Types.User.id -> t Lwt.t
