(** Errors, for the user and for the developer. *)

val%shared log : exn -> unit
(** For the developer only. *)

val%shared view : exn -> [> Html_types.p] Eliom.Content.Html.elt list Lwt.t
(** What the user sees instead of what could not be loaded. The developer knows
    why. *)

val%client catch : (unit -> unit Lwt.t) -> unit Lwt.t
(** Calls the function. If it fails, a message says so to the user. *)

val%client async : (unit -> unit Lwt.t) -> unit
(** The same, for an event handler. *)
