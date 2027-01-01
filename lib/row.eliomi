(** Lists whose items have a drawing, a title and a detail.

    The lists and the items are D nodes: the client program can add items to a
    list, and a marker of the map can refer to its item. *)

open%shared Eliom.Content.Html

val%shared list : Html_types.ul_content_fun elt list -> [> Html_types.ul] elt
(** Its items are made with {!link}. *)

val%shared titled_list :
  string -> Html_types.ul_content_fun elt list -> [> Html_types.section] elt
(** The same, under a title. *)

val%shared note : string -> [> Html_types.p] elt
(** What is written instead of a list, or after it. *)

val%shared text :
     title:Html_types.strong_content_fun elt list
  -> detail:Html_types.small_content_fun elt list
  -> [> Html_types.span] elt
(** The title over the detail. *)

val%shared link :
     ?trailing:Html_types.flow5_without_interactive elt
  -> Html_types.flow5_without_interactive elt
  -> title:Html_types.strong_content_fun elt list
  -> detail:Html_types.small_content_fun elt list
  -> Link.t
  -> [> Html_types.li] elt
(** [trailing] is shown at the end of the item; by default there is nothing. *)
