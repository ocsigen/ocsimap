(** Ways to travel. *)

type t = Walking | Cycling | Driving [@@deriving json]

val all : t list
(** In the order in which they are compared. *)
