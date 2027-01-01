(** The engine of the map, [Cartography.Map_view], in the vocabulary of the
    application. It is for the whole life of the client program: the other
    functions wait until the map is ready, and are called in order.

    Only this module and {!Map_value} know the engine. *)

open%shared Ocsimap_domain

type%shared target =
  | Place of {id : Osm_id.t; name : string; at : Lonlat.t}
      (** The map also names places that {!Place_page} does not know. *)
  | Alternative of int  (** Its rank, from 0. *)
  | Ground of Lonlat.t

type%shared touch =
  | Tap of target
  | Long_press of Lonlat.t  (** Or the right button of a mouse. *)

val%client start :
     Html_types.div Eliom.Content.Html.elt
  -> Camera.t
  -> on_view:(Camera.t -> Bounds.t -> unit)
  -> on_touch:(touch -> unit)
  -> unit
(** Puts the map in this element, and tells the user if it cannot be shown. Must
    be called once. [on_view] is called when the map stops moving. *)

val%client set_theme : Preferences.theme -> unit
(** That of the system by default. *)

val%client with_view : (Camera.t -> Bounds.t -> unit) -> unit
(** Says what the map shows. *)

val%client fly_to : ?zoom:float -> Lonlat.t -> unit
(** The zoom does not change by default. *)

val%client approach : zoom:float -> Lonlat.t -> unit
(** Goes there, with this zoom if it is less now. *)

val%client fit : Lonlat.t list -> unit
(** Shows all these positions. *)

val%client zoom_by : float -> unit
(** By this number of levels, negative to see more. *)

val%client viewpoint : height:float -> Viewpoint.t option Lwt.t
(** That of now, with the position which is seen at this height. [None] if the
    map cannot be shown. *)

val%client overview : Lonlat.t list -> Viewpoint.t option Lwt.t
(** That of {!fit}, [None] without positions either. *)

val%client prepare_film : unit -> unit
(** To call when the user may start one soon: it then starts at once. *)

val%client look : Viewpoint.t -> unit
(** At once: for a film, which calls it at each frame. *)

val%client level : unit -> unit
(** Shows the same place from above, the north up. {!fly_to}, {!approach} and
    {!fit} do so too. *)

val%client moves : unit React.E.t
(** Something else than {!look} starts to move the map: a gesture or a key of the
    user, or one of the functions above. *)

type%client covered = {left : int; bottom : int}
(** What the page covers, in pixels from the sides of the window. *)

val%client set_covered : covered -> unit
(** The other functions work in what remains visible. *)

val%client set_markers :
  (Lonlat.t * Html_types.div Eliom.Content.Html.elt) list -> unit
(** Elements that stand on their position, by the middle of their bottom edge.
    They replace the former ones. *)

val%client add_markers :
  (Lonlat.t * Html_types.div Eliom.Content.Html.elt) list -> unit
(** They do not replace the former ones. *)

val%client set_device :
  (Lonlat.t * Html_types.div Eliom.Content.Html.elt) option -> unit
(** The marker of the device, if one knows where it is. It only replaces the
    former one, and stays when the others change. *)

val%client find_routes :
     Route_profile.t
  -> origin:Lonlat.t
  -> destination:Lonlat.t
  -> Itinerary.answer Lwt.t
(** Computed in the browser. Cancelling it only cancels this search. *)

val%client show_routes : Proposal.t list -> unit
(** Draws the first route over the others, which are the alternatives of
    {!type-target}, in this order. They replace the former ones. *)
