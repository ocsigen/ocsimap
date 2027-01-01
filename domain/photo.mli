(** Pictures of places, that visitors join to their reviews. *)

type t = {file : string; author : Person.t} [@@deriving json]
