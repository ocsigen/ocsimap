(** Points of the map in the database. *)

open Ocsimap_domain

val find : Os.Types.User.id option -> Lonlat.t -> Point.t Lwt.t
(** With the name that this user has given to it, if any. *)

val change_name : Os.Types.User.id -> Point.t -> unit Lwt.t

val saved_by :
     Os.Types.User.id
  -> (Saved_list.id * CalendarLib.Calendar.t * Point.t) list Lwt.t
(** The points of the lists of a user, as {!Place_db.saved_by}. *)
