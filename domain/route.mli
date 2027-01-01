(** Routes between two stops. *)

type t = {duration : Duration.t; length : Distance.t; path : Lonlat.t list}

val middle : others:t list -> t -> Lonlat.t option
(** Halfway along the longest part of its path that none of the [others] follows
    or, if there is none, along the whole path. [None] if the path is empty. *)
