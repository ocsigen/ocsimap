(** Points of the map that are not places. *)

type t =
  { position : Lonlat.t
  ; name : string option  (** Given by the user who sees it. *)
  ; map_name : string option
        (** Of the place touched there. Only the client program has it. *)
  ; address : string option  (** The nearest one, if it is near enough. *)
  }
[@@deriving json]

val known_name : t -> string option
(** Its [name], or else its [map_name]. *)

val title : t -> string
(** Its name, its address or its position: the first one that is known. *)

val detail : t -> string option
(** Its address, when its title is a name. *)

val longest_name : int
(** In characters. *)

val check : t -> t option
(** The same point, without spaces around its name. An empty name is no name.
    [None] if it is too long. *)
