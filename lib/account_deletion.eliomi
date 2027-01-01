(** Deletion of the account of the user connected, with all their data. *)

val%client ask : unit -> unit Lwt.t
(** Asks for their password in a popup. The client program then starts again,
    without a user. *)
