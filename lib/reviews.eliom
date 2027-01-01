open%server Ocsimap_domain

let%rpc find (place : Osm_id.t) (offset : int) : Review.t list Lwt.t =
  Review_db.find place ~offset:(max 0 offset) ~limit:10
