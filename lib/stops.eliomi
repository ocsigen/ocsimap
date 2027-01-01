(** What the server knows of the ends of an itinerary. *)

open%shared Ocsimap_domain

val%shared find : Endpoint.t -> Stop.t option Lwt.t
(** [None] if it does not exist, or for an address that the user has not given.
*)

val%shared my_addresses : unit -> User_address.t list Lwt.t
(** Those of the user connected, the home first. *)
