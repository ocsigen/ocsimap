(** The layout of all the pages: a map and a panel. *)

open%shared Ocsimap_domain

val%shared page :
     ?markers:Marker.t list
  -> ?subject:Lonlat.t list
  -> ?privacy:Ocsimap_map.privacy
  -> ?touch:(Map_engine.touch -> unit Lwt.t) Eliom.Client_value.t
  -> Os.Types.User.id option
  -> Panel.t
  -> Os.Page.content Lwt.t
(** The map shows the [markers], none by default, and goes to the positions that
    are the [subject] of the page, if any. A page is [Public] by default. [touch]
    is what touching the map does, {!open_touched} by default. Touching a name of
    the map that has no page is the same as touching this point for long, and
    {!Map_name} remembers it.

    Users who have not given their name yet see a form instead of the panel. *)

val%client open_touched : Map_engine.touch -> unit Lwt.t
(** Opens the page of a place or, if the touch is long, that of a point. *)

val%shared text_page :
     Os.Types.User.id option
  -> title:string
  -> Html_types.div_content_fun Eliom.Content.Html.elt list
  -> Os.Page.content Lwt.t
(** A page whose panel only has a title and a text. *)

val%shared get_user : Os.Types.User.id option -> Os.Types.User.t option Lwt.t
(** What the pages show of the user connected, if any. *)
