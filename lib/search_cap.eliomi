(** The cap of the pages where one searches: the name of the application, the
    account and the search field. *)

open%shared Eliom.Content.Html

val%shared make :
     Os.Types.User.t option
  -> Html_types.header_content_fun elt
  -> [> Html_types.header] elt
(** For this user, if they are connected, and with this search field. *)

val%shared link : unit -> [> Html_types.div] elt
(** Looks like the search field, and leads to the page that has it. *)
