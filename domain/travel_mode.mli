(** Ways to travel. *)

type t = Walking | Cycling | Driving [@@deriving json]

val all : t list
(** In the order in which they are compared. *)

val to_string : t -> string
(** For the database: ["walking"], ["cycling"] or ["driving"]. *)

val of_string : string -> t option
