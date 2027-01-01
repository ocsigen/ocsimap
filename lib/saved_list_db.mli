(** Lists of places and points in the database. These functions only see and
    change the lists of the user that they are given. *)

open Ocsimap_domain

val of_user : Os.Types.User.id -> Saved_list.t list Lwt.t
(** The oldest first. *)

val containing : Os.Types.User.id -> Spot.t -> Saved_list.id list Lwt.t
(** The lists where this place or this point is. *)

val create : Os.Types.User.id -> Saved_list.look -> Saved_list.id option Lwt.t
(** [None] if the user already has a list with this name. *)

val change : Os.Types.User.id -> Saved_list.id -> Saved_list.look -> bool Lwt.t
(** [false] if the list does not exist, or if another one has this name. *)

val delete : Os.Types.User.id -> Saved_list.id -> unit Lwt.t

val add : Os.Types.User.id -> Saved_list.id -> Spot.t -> unit Lwt.t
(** Fails with {!Os.Db.No_such_resource} if the list or the place does not
    exist. *)

val remove : Os.Types.User.id -> Saved_list.id -> Spot.t -> unit Lwt.t
