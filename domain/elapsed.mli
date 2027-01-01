(** How long ago something happened, as one says it. *)

type t = Today | Days of int | Weeks of int | Months of int | Years of int
[@@deriving json]

val of_days : int -> t
(** The largest unit, and never zero of them. A day to come is [Today]. *)
