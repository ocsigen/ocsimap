(** The form with which users report a review. *)

open%client Ocsimap_domain

val%client show : Review.t -> unit Lwt.t
(** In a popup. *)
