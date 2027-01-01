(** The film of a route: the map seen by someone who follows it, close to the
    ground and much faster than in reality. They slow down in the bends. *)

type t

val is_possible : Route.t -> bool
(** [false] if the route goes nowhere. *)

val make : Route.t -> t option
(** [None] if it is not possible. *)

val duration : t -> float
(** That of the film, in seconds. *)

type moment =
  { position : Lonlat.t
  ; heading : float  (** The direction of the road, as a bearing. *)
  ; viewpoint : Viewpoint.t
  ; distance_left : Distance.t
  ; time_left : Duration.t  (** In reality. *)
  }
(** What the film shows at some time *)

val at : t -> float -> moment
(** At this time of the film, in seconds. *)

val milestones : t -> (Lonlat.t * Distance.t) list
(** Places at round distances from the end of the route, which are these
    distances. There are at most ten. *)
