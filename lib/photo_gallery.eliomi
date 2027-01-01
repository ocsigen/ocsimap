(** The photos of a place. *)

open%shared Ocsimap_domain

val%shared view : Photo.t list -> [> Html_types.div] Eliom.Content.Html.elt
(** The first ones, that open a popup where one sees all of these photos. *)

val%shared make :
     Photo.t list Eliom.Shared.React.S.t
  -> [> Html_types.div] Eliom.Content.Html.elt
(** The same, when they can change. *)
