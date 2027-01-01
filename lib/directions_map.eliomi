(** What the browser does for an itinerary: it computes the routes, and shows
    them on the map. *)

open%shared Ocsimap_domain

type%shared ends = Location.t option * Location.t option
(** The origin and the destination. [None] if the device does not say where it
    is. *)

val%shared known_ends : Stop.t -> Stop.t -> ends option
(** [None] if the device has to be asked. *)

val%client locate : Stop.t -> Stop.t -> ends Lwt.t
(** Asks the device if necessary. *)

type%client change := (Itinerary.t -> Itinerary.t) -> unit

val%client start :
     origin:Stop.t
  -> destination:Stop.t
  -> ends
  -> Html_types.div Eliom.Content.Html.elt
  -> Ride_view.t
  -> Itinerary.t React.S.t
  -> change
  -> unit Lwt.t
(** Adds the answers to the itinerary, draws it as long as the element exists,
    and plays the film of the selected route. It does not end: cancel it when the
    user leaves the page. *)

val%client touch : change -> Map_engine.touch -> unit Lwt.t
(** Selects the alternative that the user touches. *)
