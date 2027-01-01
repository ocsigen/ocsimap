(** Addresses of web sites. *)

type t [@@deriving json]

val of_string : string -> t option
(** [None] for anything but [http] and [https], such as [javascript:]. *)

val to_string : t -> string

val host : t -> string
(** ["www.musee-moyenage.fr"], to show. *)
