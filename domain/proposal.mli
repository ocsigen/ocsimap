(** The routes proposed for an itinerary. *)

(** What makes a route worth a look. *)
type merit = Recommended | Shortest | Other

type t =
  { merit : merit
  ; route : Route.t
  ; milestone : Lonlat.t option
        (** Where the map shows its duration: a place where the other proposals
            do not go, if possible. *)
  }

val propose : recommended:Route.t -> Route.t list -> t Selection.t
(** The recommended route, selected, then the others. One of them is [Shortest]
    when it is strictly shorter than all the others. *)
