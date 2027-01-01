(** Where something is, as far as one knows. *)

type t = {position : Lonlat.t; margin : Distance.t}
(** It is probably not farther than the [margin] from the [position]. *)

val exact : Lonlat.t -> t
val position : t -> Lonlat.t

val is_rough : t -> bool
(** Whether the margin matters in a town: a computer that only knows its network
    may be wrong by several kilometres. *)

val bounds : t -> Bounds.t
(** Where it may be. *)
