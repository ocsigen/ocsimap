(** The map, which stays in place while the user goes from a page to another. *)

open%shared Ocsimap_domain

val%shared view : unit -> [> Html_types.div] Eliom.Content.Html.elt
(** Always the same element, which every page must contain. *)

type%shared privacy =
  | Public  (** The address of the page follows what the map shows. *)
  | Private
      (** It does not: the middle of the way from home would tell where this is. *)

val%client display :
     ?markers:(Lonlat.t * Html_types.div Eliom.Content.Html.elt) list
  -> ?subject:Lonlat.t list
  -> privacy
  -> (Map_engine.touch -> unit Lwt.t)
  -> unit
(** What the map does for a page, once this page is displayed. It has these
    [markers], and shows the positions of the [subject]; by default, it has no
    marker and does not move. A page of the history shows the map as it was. The
    last argument is called when the user touches the map. *)

val%client show_subject : Lonlat.t list -> unit
(** Like the [subject] of {!display}, for a page that only knows it later. *)

val%client during_film :
  on_touch:(unit -> unit) -> (unit -> unit Lwt.t) -> unit Lwt.t
(** Until the end of this film, touching the map does not do what the page
    wants, but only calls this function. *)

val%client show_device : Location.t -> unit
(** Goes where the device is and marks it, or shows all the places where it may
    be. The page becomes [Private]. *)

val%shared visible : unit -> Bounds.t
(** What the part of the map that is not covered shows. On the server, and until
    the map is ready, it is deduced from the address of the page, without the
    size of the window. *)

val%client bounds : Bounds.t option React.S.t
(** The same, when the map is ready. It changes when the map stops moving. *)
