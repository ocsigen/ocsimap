(** Identifiers of OpenStreetMap elements. They do not fit in the integers of a
    browser. *)

type element = Node | Way | Relation
type t = {element : element; id : int64} [@@deriving json]

val compare : t -> t -> int

val to_string : t -> string
(** For URLs and the database: ["n1234567"]. *)

val of_string : string -> t option
