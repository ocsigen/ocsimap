(** What the server knows of the ends of an itinerary. *)

open%shared Ocsimap_domain

val%shared find : Endpoint.t -> Stop.t option Lwt.t
(** [None] if it does not exist, or for an address that the user has not given.
*)

val%shared my_addresses : unit -> User_address.t list Lwt.t
(** Those of the user connected, the home first. *)

val%shared set_my_address : User_address.kind -> Endpoint.t -> unit Lwt.t
(** Instead of the one that the user has given before, if any. Fails for a stop
    that the server does not find, as [Here]. *)

val%shared delete_my_address : User_address.kind -> unit Lwt.t
