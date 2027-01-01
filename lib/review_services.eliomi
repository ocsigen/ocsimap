open%shared Ocsimap_domain

val%shared add_photo_service :
  (Osm_id.t, Review.news option) Ot.Picture_uploader.service
(** Receives a photo that a user joins to their review of a place. *)
