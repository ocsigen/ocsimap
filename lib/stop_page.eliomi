(** Choosing an end of an itinerary. *)

open%shared Ocsimap_domain

val%shared find_stop : Endpoint.t -> Stop.t option Lwt.t
(** [None] if it does not exist, or for the home and the work of a user who has
    not given them or is not connected. *)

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
