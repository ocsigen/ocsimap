(** What a visitor needs to sign in, or to sign up. *)

val%shared contents :
  string -> [> Html_types.p | Html_types.div] Eliom.Content.Html.elt list Lwt.t
(** Says why, then shows the buttons. *)
