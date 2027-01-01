(** The name that a user gives to a point of the map, and that nobody else sees.
*)

open%shared Ocsimap_domain

val%shared button :
     Point.t
  -> is_saved:bool Eliom.Shared.React.S.t
  -> [> Html_types.button] Eliom.Content.Html.elt
(** Asks for the name of this point. Its page is then displayed again. The button
    is there when the point is saved, or has a name to change. *)
