(** Files that the users have sent. *)

val delete : string -> unit Lwt.t
(** Deletes the file that has this path, if there is one. Never fails: nothing
    refers to this file any more, an error is only for the developer. *)
