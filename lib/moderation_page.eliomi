(** Where the moderators read the reported reviews. *)

open%shared Ocsimap_domain

val%shared contents :
  Report.t list -> [> Html_types.p | Html_types.ul] Eliom.Content.Html.elt list
