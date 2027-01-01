(** All that the database knows of a user. *)

val export : Os.Types.User.id -> string Lwt.t
(** In JSON. *)
