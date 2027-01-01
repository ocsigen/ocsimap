(** What the pages put on the map. *)

open%shared Ocsimap_domain

type%shared shape =
  | Milestone of {colour : Colour.t; icon : Icon.t; number : string option}
  | Dot  (** Where an itinerary starts. *)
  | Device  (** Where the user is. *)

type%shared label =
  | Shown of string
  | Spoken of string  (** For screen readers only. *)

(** What the page is about is [Selected]: it is larger. *)
type%shared emphasis = Ordinary | Selected

type%shared t = private
  { position : Lonlat.t
  ; shape : shape
  ; label : label
  ; emphasis : emphasis
  ; page : Spot.t option
  ; row : Html_types.li Eliom.Content.Html.D.elt option
  }
(** Data: the client program draws it. *)

val%shared milestone :
     ?number:string
  -> ?emphasis:emphasis
  -> ?page:Spot.t
  -> ?row:Html_types.li Eliom.Content.Html.D.elt
  -> label:label
  -> Colour.t
  -> Icon.t
  -> Lonlat.t
  -> t
(** A milestone that stands on this position. By default, it has no number on
    its stone, and an [Ordinary] size. It leads to this [page], if any. [row]
    shows the same thing in a list: the mouse over one of them points at the
    other. *)

val%shared place : ?row:Html_types.li Eliom.Content.Html.D.elt -> Place.t -> t
(** With its rating. It leads to the page of the place. *)

val%shared point : ?row:Html_types.li Eliom.Content.Html.D.elt -> Point.t -> t
(** It leads to the page of the point. *)

val%shared saved : Saved_list.look -> Saved_list.item -> t
(** With the look of a list where it is. It leads to its page. *)

val%shared user_address : User_address.t -> t
(** With the name of its kind. *)

val%shared selected_place : Place.t -> t
(** The place shown by the page, with its name. *)

val%shared selected_point : Point.t -> t
(** The point shown by the page, with its name if it has one. *)

val%shared device : Lonlat.t -> t

val%shared ends :
     origin:Stop.t
  -> destination:Stop.t
  -> Lonlat.t option * Lonlat.t option
  -> t list
(** Where an itinerary starts, and where it ends with its name, when their
    positions are known. *)

val%shared route : Colour.t -> Travel_mode.t -> Proposal.t -> t option
(** The duration of a route, at its milestone. *)

val%shared drawing :
  t -> [> Html_types.span | Html_types.svg] Eliom.Content.Html.elt
(** Its shape alone, for lists. *)

val%client view : t -> Lonlat.t * [> Html_types.div] Eliom.Content.Html.elt
(** For {!Map_engine.set_markers}. *)
