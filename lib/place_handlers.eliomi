open%shared Ocsimap_domain

val%shared place_handler :
  Os.Types.User.id option -> Osm_id.t -> unit -> Os.Page.content Lwt.t
(** What is known of a place, which the map shows. *)

val%shared point_handler :
  Os.Types.User.id option -> Lonlat.t -> unit -> Os.Page.content Lwt.t
(** The same for any position, with the nearest address. *)
