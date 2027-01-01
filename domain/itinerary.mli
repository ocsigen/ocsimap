(** What is known of the ways to go from a stop to another: the answers of the
    map engine, which come one after the other. *)

type failure =
  | No_route
  | Outside_map  (** One of the ends is not on the map. *)
  | No_data  (** The road network could not be read. *)
  | No_position  (** The device does not say where it is. *)

type answer = Awaited | Failed of failure | Proposed of Proposal.t Selection.t

type t
(** The profile that the user asks for, and the answers. *)

val start : Route_profile.t -> t
(** All the answers are awaited. *)

val profile : t -> Route_profile.t
(** What the user asks for. *)

val prefer : Route_profile.t -> t -> t
(** Changes the profile. The answers already known are kept. *)

val answer : t -> answer
(** The one for the profile. *)

val selected_route : t -> Route.t option
(** That of the answer for the profile. *)

val compared : t -> Travel_mode.t -> answer
(** To compare the modes: the answer for the profile if it is about this mode,
    or else for the usual profile of this mode. *)

val awaited : t -> Route_profile.t list
(** What to ask for: the profile and the other modes, without the answers
    already known. *)

val add : Route_profile.t -> answer -> t -> t
(** The answer for this profile. Nothing changes if there was one already. *)

val select : int -> t -> t
(** Selects the route of this rank, from 0, in the answer for the profile. *)

val select_alternative : int -> t -> t
(** The same, but the rank does not count the route already selected. *)
