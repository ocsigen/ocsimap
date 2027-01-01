(** A place, and a point of the map without a name. *)

open%shared Ocsimap_domain

val%shared get_place :
  Osm_id.t -> (Place.t * Place.details * Opening.moment) option Lwt.t
(** With the time it is there. *)

val%shared exists : Osm_id.t -> bool Lwt.t
(** Whether the place has a page. *)

val%shared get_point : Lonlat.t -> Point.t Lwt.t

val%shared place_page :
     Place.t
  -> Place.details
  -> Opening.moment
  -> Save_button.state
  -> Reviews.state
  -> Panel.t
(** What {!get_place} gives, whether the place is saved, and its reviews. *)

val%shared point_page : Point.t -> Save_button.state -> Panel.t
