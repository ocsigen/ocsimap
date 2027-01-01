(** Ends of an itinerary, as the user reads them. *)

open%shared Ocsimap_domain

val%shared name : Stop.t -> string

val%shared detail : Stop.t -> string option
(** Its address, unless the name says it. *)

val%shared icon : Stop.t -> Icon.t

val%shared page : Stop.t -> Link.t
(** What shows it alone, or the first page for the stops of the user. *)
