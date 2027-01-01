(** Colours that distinguish people, and lists of places. *)

type t = Blue | Orange | Green | Violet | Pink [@@deriving json]

val all : t list
(** In the order in which they are shown. *)

val to_string : t -> string
(** For the database: ["blue"]. *)

val of_string : string -> t option
(** The inverse of {!to_string}. *)

val of_userid : int64 -> t
(** Always the same for a user. *)
