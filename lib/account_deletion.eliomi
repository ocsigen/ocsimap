(** Deletion of the account of the user connected, with all their data. *)

val%shared button : unit -> [> Html_types.button] Eliom.Content.Html.elt
(** Asks for their password in a popup, or only whether they agree if their
    password is not needed. The client program then starts again, without a
    user. *)
