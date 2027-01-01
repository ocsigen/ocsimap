(** What the user has saved, with the markers of the map. *)

open%shared Ocsimap_domain

val%shared saved_page : unit -> (Marker.t list * Panel.t) Lwt.t
(** The addresses and all the lists of the user connected. *)

val%shared list_page : Saved_list.t -> Marker.t list * Panel.t
(** The places of a list. *)
