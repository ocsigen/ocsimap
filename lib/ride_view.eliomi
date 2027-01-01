(** The film of a route on the map: {!Ocsimap_domain.Ride}, and its controls in
    place of the panel. *)

open%client Ocsimap_domain

type%shared t
(** The player of a page. *)

val%client make : unit -> t

val%client start : t -> unit
(** Asks for the film, which {!serve} shows. *)

val%client is_showing : t -> bool React.S.t
(** The map shows the film, until the user wants to see it from above. *)

val%client serve :
     t
  -> markers:(Lonlat.t * Html_types.div Eliom.Content.Html.elt) list
  -> (unit -> Route.t option)
  -> unit Lwt.t
(** Shows the film of the route each time it is asked for, with these [markers].
    Touching the map stops it, or starts it again. At the end, the map shows the
    whole route from above, without any marker nor route drawn. The promise does
    not end: cancel it when the user leaves the page. *)
