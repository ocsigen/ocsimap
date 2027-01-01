(** The button that saves a place or a point in the lists of the user. A visitor
    signs in first, then finds again what they were doing. *)

open%shared Ocsimap_domain

type%shared state

val%shared get_state : Spot.t -> state Lwt.t
(** Where the user has saved it, and whether they have just signed in to
    save it. *)

val%shared make :
  Spot.t -> state -> [> Html_types.button] Eliom.Content.Html.elt
(** Says whether it is saved. Opens the choice of the lists by itself for
    a user who has just signed in to save it. *)
