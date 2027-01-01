(** Ratings of places by their visitors. *)

type t = One | Two | Three | Four | Five [@@deriving json]

val all : t list
(** From the worst to the best. *)

val to_int : t -> int
(** From 1 to 5. *)

val of_int : int -> t option
(** The inverse of {!to_int}. *)

type summary = {average : float; count : int} [@@deriving json]
(** The [average] is from 1 to 5, and there is at least one rating. *)
