(** Finding a place or an address, with a search or on the map. *)

open%shared Ocsimap_domain

val%shared cap :
     title:string
  -> back:Link.t
  -> (Endpoint.t -> unit Lwt.t) Eliom.Client_value.t
  -> [> Html_types.header] Eliom.Content.Html.elt
(** A search field, that calls the function with what the user chooses. *)

val%client touch : (Endpoint.t -> unit Lwt.t) -> Map_engine.touch -> unit Lwt.t
(** Calls the function with what the user touches: a place or a point. *)

val%shared endpoint : Suggestion.found -> Endpoint.t
