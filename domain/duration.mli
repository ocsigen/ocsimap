(** Durations of trips, at least a minute. *)

type t [@@deriving json]

val of_seconds : float -> t
(** The nearest number of minutes. *)

val to_minutes : t -> int
