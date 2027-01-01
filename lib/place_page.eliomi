(** A place, and a point of the map without a name. *)

open%shared Ocsimap_domain

val%shared get_place :
  Osm_id.t -> (Place.t * Place.details * Opening.moment) option Lwt.t
(** With the time it is there. *)

val%shared exists : Osm_id.t -> bool Lwt.t
(** Whether the place has a page. *)

val%shared place_page :
     Place.t
  -> Place.details
  -> Opening.moment
  -> Save_button.state
  -> Review.t list
  -> Panel.t
(** What {!get_place} gives, whether the place is saved, and its last reviews. *)

val%shared point_page : Lonlat.t -> Panel.t Lwt.t
(** With the nearest address. *)
