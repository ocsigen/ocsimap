(** Photos of the visitors. *)

open%shared Ocsimap_domain

val%shared uri : string -> Eliom.Content.Html.uri
(** Where a file is, given its name. *)

val%shared make : Photo.t -> [> Html_types.img] Eliom.Content.Html.elt

val%client chosen :
     alt:string
  -> Js_of_ocaml.File.file Js_of_ocaml.Js.t
  -> [> Html_types.img] Eliom.Content.Html.elt * bool Lwt.t
(** A photo that the user has just chosen. Can the browser read it? *)
