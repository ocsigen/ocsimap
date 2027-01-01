(** How to go from a stop to another. *)

open%shared Ocsimap_domain

val%shared make :
     Directions_services.request
  -> origin:Stop.t
  -> destination:Stop.t
  -> Panel.t * (Map_engine.touch -> unit Lwt.t) Eliom.Client_value.t
(** The panel compares the travel modes and the routes, which the browser
    computes. With what touching the map does: it can choose a route. *)
