(** Those who decide what becomes of the reported reviews: the users of the
    group ["admin"]. *)

val%server check : Os.Types.User.id -> unit Lwt.t
(** @raise Os.Session.Permission_denied for the other users. *)

val%shared am_i : unit -> bool Lwt.t
(** Whether the user is one of them. *)
