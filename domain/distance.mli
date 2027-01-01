(** Distances. *)

type t [@@deriving json]

val of_metres : float -> t
val to_metres : t -> float
val compare : t -> t -> int

(** What is worth writing: a multiple of ten metres, or tenths of a kilometre. *)
type rounded = Metres of int | Kilometres of float

val round : t -> rounded
(** Kilometres from 995 metres. *)
