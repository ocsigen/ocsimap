(** Days of the week. *)

type t = Monday | Tuesday | Wednesday | Thursday | Friday | Saturday | Sunday
[@@deriving json]

val all : t list
(** From Monday. *)

val from : t -> t list
(** The seven days, from this one. *)

val next : t -> t
val previous : t -> t
