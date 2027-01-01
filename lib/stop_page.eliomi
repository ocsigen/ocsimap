(** Choosing an end of an itinerary. *)

open%shared Ocsimap_domain

(** The end to choose. *)
type%shared side = Origin | Destination

val%shared make :
     side
  -> Directions_services.request
  -> Stop.t option
  -> (Panel.t * (Map_engine.touch -> unit Lwt.t) Eliom.Client_value.t) Lwt.t
(** Leads to the same request with this end, which the user finds with a search,
    in a list or, by touching it, on the map. The other end, if it is known, is
    where the user comes from. *)
