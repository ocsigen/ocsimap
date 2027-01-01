(** Access with a wheelchair. *)

type t = Accessible | Limited | Not_accessible [@@deriving json]

val of_string : string -> t option
(** Reads the [wheelchair] tag of OpenStreetMap. *)
