(** A place, or a point of the map, in a list. *)

val%shared make :
     ?trailing:Html_types.flow5_without_interactive Eliom.Content.Html.elt
  -> Ocsimap_domain.Place.t
  -> [> Html_types.li] Eliom.Content.Html.elt
(** [trailing] is shown at the end; by default there is nothing. *)

val%shared point :
  Ocsimap_domain.Point.t -> [> Html_types.li] Eliom.Content.Html.elt
