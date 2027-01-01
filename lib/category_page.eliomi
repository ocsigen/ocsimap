open%shared Ocsimap_domain

val%shared category_page : Category.t -> (Marker.t list * Panel.t) Lwt.t
(** The places of this category that the map shows. *)
