(** Ratings of places by their visitors. *)

type summary = {average : float; count : int} [@@deriving json]
(** The [average] is from 1 to 5, and there is at least one rating. *)
