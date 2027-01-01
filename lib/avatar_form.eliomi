(** The picture of the user, and the button that changes it. *)

val%shared make : Os.Types.User.t -> [> Html_types.div] Eliom.Content.Html.elt
(** The new picture takes the place of the other one as soon as it is saved. *)
