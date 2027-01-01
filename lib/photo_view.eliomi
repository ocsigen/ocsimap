(** Photos of the visitors. *)

open%shared Ocsimap_domain

val%shared uri : string -> Eliom.Content.Html.uri
(** Where a file is, given its name. *)

val%shared make : Photo.t -> [> Html_types.img] Eliom.Content.Html.elt
