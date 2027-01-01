(** What a search finds, in lists. *)

open%shared Ocsimap_domain
open%shared Eliom.Content.Html

val%shared name : Suggestion.t -> string

val%shared contents :
  ?query:string -> Suggestion.t -> [> Html_types.svg | Html_types.span] elt list
(** Its icon and its texts. What matches the [query] is highlighted, nothing by
    default. *)

val%shared row :
  destination:(Suggestion.t -> Link.t) -> Suggestion.t -> [> Html_types.li] elt
(** The item of a list. It leads to its [destination]. *)
