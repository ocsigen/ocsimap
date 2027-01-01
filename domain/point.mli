(** Points of the map that are not places. *)

type t =
  { position : Lonlat.t
  ; address : string option  (** The nearest one, if it is near enough. *)
  }
[@@deriving json]

val title : t -> string
(** Its address or, without any, its position. *)
