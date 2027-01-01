(** A field in which the user writes a name. *)

open%client Eliom.Content.Html

val%client make :
     ?a:Html_types.input_attrib attrib list
  -> label:string
  -> longest:int
  -> string
  -> [> Html_types.input] elt
(** With this name to start with. [longest] is in characters. *)

val%client text : Html_types.input elt -> string
val%client focus : Html_types.input elt -> unit
