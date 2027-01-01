(** Links as values, for the widgets that contain a link.

    [Eliom.Service.preapply] would also make a value of a service and its
    parameters, but each call creates a client value that is sent with the page. *)

type%shared t

val%shared to_ :
     ( 'params
     , unit
     , Eliom.Service.get
     , _
     , _
     , _
     , _
     , [< `WithSuffix | `WithoutSuffix]
     , _
     , unit
     , Eliom.Service.non_ocaml
     )
     Eliom.Service.t
  -> 'params
  -> t
(** [to_ service params] leads to a page of the application. *)

val%shared make :
     ?a:Html_types.a_attrib Eliom.Content.Html.attrib list
  -> 'a Eliom.Content.Html.elt list
  -> t
  -> [> 'a Html_types.a] Eliom.Content.Html.elt
(** The link with these contents. *)

val%client follow : t -> unit Lwt.t
(** What a click on the link does. *)
