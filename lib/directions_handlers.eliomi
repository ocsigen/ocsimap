open%shared Ocsimap_domain

val%shared directions_handler :
     Os.Types.User.id option
  -> Endpoint.t option * (Endpoint.t option * Route_profile.t option)
  -> unit
  -> Os.Page.content Lwt.t
(** The itineraries between two ends or, if one is missing, the question. *)
