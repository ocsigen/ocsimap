(** Moves over the map, frame by frame. *)

open%client Ocsimap_domain

val%client is_wanted : unit -> bool
(** Some users ask their device for less motion: {!to_} is then immediate. *)

type%client clock
(** The time of a frame. *)

val%client now : unit -> clock

val%client next_frame : clock -> (clock * float) Lwt.t
(** The next one, and how many seconds after this one it is. This is never long:
    a hidden window has no frames, and what it shows waits. *)

val%client to_ : (unit -> Viewpoint.t) -> unit Lwt.t
(** Goes there from what the map shows. The goal may move meanwhile. *)
