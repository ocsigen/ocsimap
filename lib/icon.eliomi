(** The icons of the interface, a single family of outlines on a 24 by 24 grid.
    They are decorative: a text, visible or not, always carries the meaning. *)

open%shared Eliom.Content

type%shared t =
  | Accessibility
  | Back
  | Bed
  | Bicycle
  | Bookmark
  | Briefcase
  | Camera
  | Car
  | Clock
  | Close
  | Coffee
  | Croissant
  | Cross
  | Cutlery
  | Download
  | Flag
  | Footprints
  | Globe
  | Heart
  | House
  | Landmark
  | Locate
  | Log_out
  | Map
  | Map_pin
  | Minus
  | Navigation
  | Pause
  | Pencil
  | Play
  | Plus
  | Replay
  | Route
  | Search
  | Share
  | Star
  | Swap
  | Train
  | Trash
  | Trees
  | User

val%shared of_category : Ocsimap_domain.Category.t -> t
val%shared of_travel_mode : Ocsimap_domain.Travel_mode.t -> t
val%shared of_address_kind : Ocsimap_domain.User_address.kind -> t
val%shared of_symbol : Ocsimap_domain.Saved_list.symbol -> t
val%shared view : t -> [> Html_types.svg] Html.elt

val%shared drawing : t -> [> Svg_types.g] Svg.elt
(** The same drawing, to be placed inside another SVG image. *)

val%shared size : float
(** Side of the square in which icons are drawn. *)
