open%shared Ocsimap_domain

val%server now : unit -> Opening.moment
(** Where the places are. *)

val%shared make :
     now:Opening.moment
  -> Place.opening
  -> [> Html_types.flow5] Eliom.Content.Html.elt
(** Whether the place is open [now], then the hours of the week. *)
