(** Times of the day. *)

type t = private {hour : int; minute : int} [@@deriving json]

val make : int -> int -> t option
(** [None] unless it is between 0:00 and 23:59. *)

val of_minutes : int -> t
(** Minutes from midnight. *)

val compare : t -> t -> int
(** The earliest first. *)

val add : t -> Duration.t -> t
(** Goes on with the next day after midnight. *)
