(** The photos of a review, in the form where the user writes it. *)

open%client Js_of_ocaml

type%client t =
  { contents : Html_types.div Eliom.Content.Html.elt
  ; kept : unit -> string list  (** Among those of the published review. *)
  ; chosen : unit -> File.file Js.t list  (** The new ones. *)
  }

val%client make : string list -> t
(** Given the files of the published review. *)
