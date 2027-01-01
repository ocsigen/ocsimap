(** Between the types of the engine and those of the application. *)

open%client Ocsimap_domain
module%client Map_view = Cartography.Map_view

(** {1 From the engine} *)

val%client lonlat : Map_view.position -> Lonlat.t
val%client camera : Map_view.view -> Camera.t
val%client bounds : Map_view.view -> Bounds.t
val%client osm_id : Map_view.place -> Osm_id.t
val%client viewpoint : Map_view.viewpoint -> Viewpoint.t

val%client answer :
  (Map_view.itinerary, Map_view.failure) result -> Itinerary.answer

(** {1 To the engine} *)

val%client position : Lonlat.t -> Map_view.position
val%client map_viewpoint : Viewpoint.t -> Map_view.viewpoint
val%client profile : Route_profile.t -> Map_view.profile

val%client itinerary : Proposal.t Selection.t -> Map_view.itinerary
(** The selected route, and the others in the same order. *)
