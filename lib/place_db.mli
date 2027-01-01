(** Places and addresses in the database. *)

open Ocsimap_domain

val find : Osm_id.t -> (Place.t * Place.details) option Lwt.t
(** Even if it has disappeared from OpenStreetMap: it still has its reviews. *)

val exists : Osm_id.t -> bool Lwt.t
(** Whether {!find} finds something. *)

val count_in : Category.t -> Bounds.t -> int Lwt.t
(** The places of this category in this part of the map, without those that have
    disappeared, here and below. *)

val find_in :
     Category.t
  -> Bounds.t
  -> near:Lonlat.t
  -> offset:int
  -> limit:int
  -> Place.t list Lwt.t
(** The nearest first. *)

val saved_by :
     Os.Types.User.id
  -> (Saved_list.id * CalendarLib.Calendar.t * Place.t) list Lwt.t
(** The places of the lists of a user, with the time when they have been saved,
    the last one first. *)

val id : string -> Osm_id.t
val category : string -> Category.t
