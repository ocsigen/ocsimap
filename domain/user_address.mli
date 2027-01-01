(** Addresses that a user gives once for all. *)

type kind = Home | Work [@@deriving json]
type t = {kind : kind; address : string; position : Lonlat.t} [@@deriving json]

val kinds : kind list

val string_of_kind : kind -> string
(** For URLs and the database: ["home"] or ["work"]. *)

val kind_of_string : string -> kind option

val find : kind -> t list -> t option
(** The first address of this kind. *)
