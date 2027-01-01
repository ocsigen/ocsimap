open%server Ocsimap_domain

let%rpc add myid (review : Review.id) (reason : Report.reason) : bool Lwt.t =
  Report_db.add myid review reason ~daily_limit:20
