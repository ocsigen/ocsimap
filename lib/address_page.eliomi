(** Giving the address of the home or of the work. *)

open%shared Ocsimap_domain

val%shared links :
  User_address.t list -> [> Html_types.li] Eliom.Content.Html.elt list
(** To change these addresses, or to give those that are missing. For
    {!Row.list}. *)

val%shared make :
     User_address.kind
  -> User_address.t option
  -> Panel.t * (Map_engine.touch -> unit Lwt.t) Eliom.Client_value.t
(** The address that the user has given before, if any, can be deleted. The
    function is for what they touch on the map. *)
