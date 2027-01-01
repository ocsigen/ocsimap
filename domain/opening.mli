(** Opening hours of places. *)

type range = {opens : Clock.t; closes : Clock.t}
(** Until the next day when it does not close after it opens. *)

(** Every day is in the list, and the place opens at least once. *)
type t = private Always | Weekly of (Weekday.t * range list) list
[@@deriving json]

val of_string : string -> t option
(** Reads the usual forms of the [opening_hours] tag of OpenStreetMap, as
    ["Mo-Fr 09:00-12:30,14:00-19:00; Sa 10:00-18:00; PH off"]. What is said of
    holidays, and of dates when the place is closed, is ignored. [None]
    for what depends on the season, for example, or is not understood. *)

type moment = {day : Weekday.t; time : Clock.t} [@@deriving json]
type next_opening = Today of Clock.t | On of Weekday.t * Clock.t

type status =
  | Always_open
  | Open of {closes : Clock.t}
  | Closed of next_opening option

val status : t -> moment -> status
(** Whether the place is open at this moment, and what happens next. *)
