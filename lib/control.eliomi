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

val%shared download :
     ?icon:Icon.t
  -> file:string
  -> service:
       ( unit
       , unit
       , Eliom.Service.get
       , _
       , _
       , _
       , _
       , [< `WithSuffix | `WithoutSuffix]
       , _
       , unit
       , Eliom.Service.non_ocaml
       )
       Eliom.Service.t
  -> string
  -> [> [> Html_types.span | Html_types.svg] Html_types.a] elt
(** Saves what the service sends under this name. *)

val%shared icon_link :
  Icon.t -> string -> Link.t -> [> [> Html_types.svg] Html_types.a] elt
(** The text is the accessible name, here and in {!icon_button}. *)

val%shared icon_button :
     ?a:Html_types.button_attrib attrib list
  -> Icon.t
  -> string
  -> [> Html_types.button] elt

val%client photo_chooser :
     ?icon:Icon.t
  -> string
  -> (Js_of_ocaml.File.file Js_of_ocaml.Js.t -> unit)
  -> [> Html_types.label] elt
(** Looks like a button. The function receives the photo that the user chooses,
    of one of the formats of {!Ocsimap_domain.Picture_format}. *)

val%client photos_chooser :
     ?a:Html_types.label_attrib attrib list
  -> ?icon:Icon.t
  -> string
  -> (Js_of_ocaml.File.file Js_of_ocaml.Js.t list -> unit)
  -> [> Html_types.label] elt
(** The same, for several photos at once. *)

val%shared row : Html_types.div_content_fun elt list -> [> Html_types.div] elt
(** Controls side by side, over the whole width of a panel. *)
