(** A field in which the user writes a short text, for the popups. *)

open%client Eliom.Content.Html

val%client make :
     ?a:Html_types.input_attrib attrib list
  -> ?kind:[`Text | `Password]
  -> label:string
  -> string
  -> [> Html_types.input] elt
(** With this text to start with. [kind] is [`Text] by default. *)

val%client text : Html_types.input elt -> string
val%client focus : Html_types.input elt -> unit
