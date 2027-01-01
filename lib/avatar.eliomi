val%shared make :
  Os.Types.User.t -> [> Html_types.img | Html_types.span] Eliom.Content.Html.elt
(** The picture of a user, or their initials. It is decorative: write their name
    next to it, visible or not. *)
