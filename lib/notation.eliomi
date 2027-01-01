(** Values of the domain as the user reads them, in the current language. *)

open%shared Ocsimap_domain

val%shared decimal : float -> string
(** With a single digit after the point. *)

val%shared distance : Distance.t -> string

val%shared rough_position : Location.t -> string
(** A sentence: how well the position of the user is known. *)

val%shared clock : Clock.t -> string
val%shared weekday : Weekday.t -> string

val%shared weekday_in_sentence : Weekday.t -> string
(** Without a capital letter in French. *)

val%shared category : ?many:bool -> Category.t -> string
(** The plural if [many] is true (false by default). *)

val%shared suggestion_kind : Suggestion.kind -> string
val%shared wheelchair : Wheelchair.t -> string

val%shared is_many : int -> bool
(** Whether a name takes the plural after this number. *)

val%shared duration : Duration.t -> string
val%shared elapsed : Elapsed.t -> string

val%shared rating : Rating.t -> string
(** Its number of stars. *)

val%shared travel_mode : Travel_mode.t -> string
val%shared cycling_style : Route_profile.cycling_style -> string
val%shared merit : Proposal.merit -> string

val%shared symbol : Saved_list.symbol -> string
(** Its name, for screen readers. *)

val%shared tint : Tint.t -> string
(** The same. *)

val%shared address_kind : User_address.kind -> string
(** ["Domicile"] or ["Travail"]. *)

val%shared report_reason : Report.reason -> string
val%shared theme : Preferences.theme -> string
