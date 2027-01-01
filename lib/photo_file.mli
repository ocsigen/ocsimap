(** Files of the photos that visitors join to their reviews. *)

val store : string -> string option Lwt.t
(** Makes a smaller copy of a picture, whose path is given, without what the
    camera has written in it, such as the position. Returns the name of the new
    file, or [None] if the picture cannot be read. *)

val delete : string -> unit Lwt.t
(** Deletes a file, whose name is given. *)
