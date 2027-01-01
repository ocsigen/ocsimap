open%server Ocsimap_domain

let%server add_photo_service :
    (Osm_id.t, Review.news option) Ot.Picture_uploader.service =
  Ot.Picture_uploader.mk_service "add_review_photo" [%json: Osm_id.t]

let%client add_photo_service = ~%add_photo_service
