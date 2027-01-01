(** What the user asks for and has to wait for. *)

val%client answer : (unit -> 'a Lwt.t) -> 'a option Lwt.t
(** What the function finds. [None] if the user has asked for something else, or
    left the page, before it came. *)
