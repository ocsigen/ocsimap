(** What the browser does for an itinerary: it computes the routes, and shows
    them on the map. *)

open%shared Ocsimap_domain

type%shared ends = Lonlat.t option * Lonlat.t option
(** The origin and the destination. *)

val%client locate : Stop.t -> Stop.t -> ends Lwt.t
(** Where the ends are. [None] if the device does not say where it is. *)

type%client change := (Itinerary.t -> Itinerary.t) -> unit

val%client start :
     origin:Stop.t
  -> destination:Stop.t
  -> ends Lwt.t
  -> Html_types.div Eliom.Content.Html.elt
  -> Itinerary.t React.S.t
  -> change
  -> unit Lwt.t
(** Adds the answers to the itinerary, and draws it as long as the element
    exists. It does not end: cancel it when the user leaves the page. *)

val%client touch : change -> Map_engine.touch -> unit Lwt.t
(** Selects the alternative that the user touches. *)
