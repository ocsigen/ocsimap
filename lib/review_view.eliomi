(** A review, in the lists. *)

open%shared Ocsimap_domain

val%shared make :
     ?action:Html_types.header_content_fun Eliom.Content.Html.elt
  -> Review.t
  -> [> Html_types.header | Html_types.p] Eliom.Content.Html.elt list
(** Without its photos. [action] comes after the rating; by default there is
    nothing. *)
