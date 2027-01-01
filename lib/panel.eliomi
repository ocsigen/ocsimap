(** The only panel of a page: a large milestone standing at the bottom of the
    window, on the left of a large one, over the whole width of a phone, where a
    finger moves it. The map knows what it covers. *)

open%shared Eliom.Content.Html

(** Initial height on a phone. *)
type%shared height = Low | Medium | High

type%shared t

val%shared make :
     height
  -> title:string
  -> cap:Html_types.div_content_fun elt
  -> Html_types.div_content_fun elt list
  -> t
(** The [title] is that of the page. *)

val%shared title : t -> string

val%shared view : t -> [> Html_types.div] elt
(** The same element at each call. *)
