(** What the user connected prefers, which the whole application follows. *)

open%shared Ocsimap_domain

val%shared get : unit -> Preferences.t Lwt.t
(** {!Preferences.default} for a visitor. *)

val%client change : Preferences.change -> unit Lwt.t
(** Saves the change, then applies it. *)

val%shared theme_attribute :
  Preferences.t -> [> `User_data] Eliom.Content.Html.attrib
(** For the [<html>] element, where the style sheet reads the theme. *)
