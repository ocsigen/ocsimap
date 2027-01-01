(** Formats of the pictures that visitors can send. *)

type t = Jpeg | Png | Webp

val all : t list

val name : t -> string
(** As in {!media_type}. *)

val media_type : t -> string
(** [image/name] *)

val of_header : string -> t option
(** Reads the first {!header_length} bytes of a file, whatever its name says. *)

val header_length : int
