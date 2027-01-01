(** The reviews of a place, in its page. *)

open%shared Ocsimap_domain

val%shared make :
  Osm_id.t -> Review.t list -> [> Html_types.section] Eliom.Content.Html.elt
(** Starts with these reviews, and finds the next ones when the user comes to
    their end. *)
