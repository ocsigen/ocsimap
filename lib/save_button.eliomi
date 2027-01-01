(** The button that saves a place in the lists of the user. A visitor signs in
    first, then finds again what they were doing. *)

open%shared Ocsimap_domain

type%shared state

val%shared get_state : Osm_id.t -> state Lwt.t
(** Where the user has saved this place, and whether they have just signed in to
    save it. *)

val%shared make :
  Osm_id.t -> state -> [> Html_types.button] Eliom.Content.Html.elt
(** Says whether the place is saved. Opens the choice of the lists by itself for
    a user who has just signed in to save it. *)
