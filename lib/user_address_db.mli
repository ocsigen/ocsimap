(** The addresses of the users in the database. *)

open Ocsimap_domain

val of_user : Os.Types.User.id -> User_address.t list Lwt.t
(** The home first. *)
