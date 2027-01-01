(** Pictures of people, or their initials. They are decorative: write the name
    next to them, visible or not. *)

open%shared Ocsimap_domain

val%shared make :
  Person.t -> [> Html_types.img | Html_types.span] Eliom.Content.Html.elt

val%shared of_user :
  Os.Types.User.t -> [> Html_types.img | Html_types.span] Eliom.Content.Html.elt

val%shared person_of_user : Os.Types.User.t -> Person.t

val%server delete_file : string option -> unit Lwt.t
(** Deletes the file of a picture that is not used any more, if there was one. *)
