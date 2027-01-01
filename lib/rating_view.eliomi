open%shared Ocsimap_domain

val%shared stars : Rating.t -> [> Html_types.span] Eliom.Content.Html.elt

val%shared summary :
  Rating.summary -> [> Html_types.span] Eliom.Content.Html.elt
(** The average, a star, and the number of reviews. *)

val%shared spoken : Rating.summary -> string
(** For screen readers, where the average is only drawn. *)
