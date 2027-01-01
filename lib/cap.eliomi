(** The coloured top of a panel. *)

open%shared Eliom.Content.Html

val%shared make :
     Colour.t
  -> Html_types.header_content_fun elt list
  -> [> Html_types.header] elt

val%shared titled :
     ?action:Html_types.header_content_fun elt
  -> Colour.t
  -> back:Link.t
  -> Html_types.div_content_fun elt list
  -> [> Html_types.header] elt
(** Starts with a link to the page that leads to this one. The [action], a button
    with an icon, is the main one of the page. *)
