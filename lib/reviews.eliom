open%shared Ocsimap_domain

type%shared state =
  {last : Review.t list; mine : Review.t option; is_wanted : bool}
[@@deriving json]

let%rpc find (place : Osm_id.t) (offset : int) : Review.t list Lwt.t =
  Review_db.find place ~offset:(max 0 offset) ~limit:10

let%rpc get myid_o (place : Osm_id.t) : state Lwt.t =
  Review_news.listen place;
  let mine =
    match myid_o with
    | None -> Lwt.return_none
    | Some myid -> Review_db.written_by myid place
  in
  let%lwt last, mine = Lwt.both (find place 0) mine in
  Lwt.return {last; mine; is_wanted = Wanted_action.is_wanted (Review place)}

let%server news place change =
  let%lwt found = Place_db.find place in
  let summary = Option.bind found (fun ({Place.rating; _}, _) -> rating) in
  let news = {Review.change; summary} in
  Review_news.tell place news;
  Lwt.return_some news

let%rpc publish myid (place : Osm_id.t) (opinion : Review.opinion) :
    Review.news option Lwt.t =
  let published =
    match Review.check opinion with
    | Some opinion when Os.User.is_complete (Os.Current_user.get_current_user ())
      ->
        Review_db.publish myid place opinion ~daily_limit:20
    | Some _ | None -> Lwt.return_none
  in
  match%lwt published with
  | Some review -> news place (Published review)
  | None -> Lwt.return_none

let%rpc delete myid (place : Osm_id.t) : Review.news option Lwt.t =
  match%lwt Review_db.delete myid place with
  | Some id -> news place (Deleted id)
  | None -> Lwt.return_none
