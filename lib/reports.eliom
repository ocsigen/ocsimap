open%server Ocsimap_domain

let%rpc add myid (review : Review.id) (reason : Report.reason) : bool Lwt.t =
  Report_db.add myid review reason ~daily_limit:20

let%rpc get myid () : Report.t list Lwt.t =
  let%lwt () = Moderator.check myid in
  Report_db.find ~limit:50

let%rpc settle
    myid (review : Review.id) (last : Report.id) (decision : Report.decision) :
    unit Lwt.t =
  let%lwt () = Moderator.check myid in
  match decision with
  | Keep -> Report_db.forget review ~until:last
  | Delete -> Reviews.delete_of_anybody review
