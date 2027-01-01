(** Buttons, and links that look like them. *)

open%shared Eliom.Content.Html

(** [Primary] is for the main action of a page. *)
type%shared emphasis = Primary | Secondary

val%shared link :
     ?emphasis:emphasis
  -> ?icon:Icon.t
  -> string
  -> Link.t
  -> [> [> Html_types.span | Html_types.svg] Html_types.a] elt
(** [emphasis] is [Secondary] by default, here and in {!button}. *)

val%shared button :
     ?a:Html_types.button_attrib attrib list
  -> ?emphasis:emphasis
  -> ?kind:[`Button | `Submit]
  -> ?icon:Icon.t
  -> string
  -> [> Html_types.button] elt
(** [kind] is [`Button] by default. *)

val%shared button_with :
     ?a:Html_types.button_attrib attrib list
  -> ?emphasis:emphasis
  -> ?kind:[`Button | `Submit]
  -> ?icon:Icon.t
  -> Html_types.span_content_fun elt
  -> [> Html_types.button] elt
(** The same, with a text that can change. *)

val%shared icon_link :
  Icon.t -> string -> Link.t -> [> [> Html_types.svg] Html_types.a] elt
(** The text is the accessible name, here and in {!icon_button}. *)

val%shared icon_button :
     ?a:Html_types.button_attrib attrib list
  -> Icon.t
  -> string
  -> [> Html_types.button] elt

val%client file_chooser :
     ?a:Html_types.label_attrib attrib list
  -> ?icon:Icon.t
  -> accept:string list
  -> string
  -> (Js_of_ocaml.File.file Js_of_ocaml.Js.t list -> unit)
  -> [> Html_types.label] elt
(** Looks like a button. The function receives the files that the user chooses,
    of the media types [accept]. *)

val%shared row : Html_types.div_content_fun elt list -> [> Html_types.div] elt
(** Controls side by side, over the whole width of a panel. *)
