(** The addresses of the users in the database. *)

open Ocsimap_domain

val of_user : Os.Types.User.id -> User_address.t list Lwt.t
(** The home first. *)

val set : Os.Types.User.id -> User_address.t -> unit Lwt.t
(** Instead of the address of the same kind, if any. *)

val delete : Os.Types.User.id -> User_address.kind -> unit Lwt.t
