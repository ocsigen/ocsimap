open%shared Ocsimap_domain

type%shared state =
  { last : Review.t list
  ; mine : Review.t option
  ; photos : Photo.t list
  ; is_wanted : bool
  }
[@@deriving json]

let%server photo_limit = 20

let%rpc find (place : Osm_id.t) (offset : int) : Review.t list Lwt.t =
  Review_db.find place ~offset:(max 0 offset) ~limit:10

let%rpc get myid_o (place : Osm_id.t) : state Lwt.t =
  Review_news.listen place;
  let mine =
    match myid_o with
    | None -> Lwt.return_none
    | Some myid -> Review_db.written_by myid place
  in
  let%lwt (last, mine), photos =
    Lwt.both
      (Lwt.both (find place 0) mine)
      (Review_db.photos place ~limit:photo_limit)
  in
  Lwt.return
    {last; mine; photos; is_wanted = Wanted_action.is_wanted (Review place)}

let%server news place change =
  let%lwt found, photos =
    Lwt.both (Place_db.find place) (Review_db.photos place ~limit:photo_limit)
  in
  let summary = Option.bind found (fun ({Place.rating; _}, _) -> rating) in
  let news = {Review.change; summary; photos} in
  Review_news.tell place news;
  Lwt.return news

let%server news_of_user myid place =
  match%lwt Review_db.written_by myid place with
  | Some review -> Lwt.map Option.some (news place (Published review))
  | None -> Lwt.return_none

let%rpc publish
    myid
    (place : Osm_id.t)
    (opinion : Review.opinion)
    (kept_photos : string list) : Review.answer Lwt.t =
  if not (Os.User.is_complete (Os.Current_user.get_current_user ()))
  then Lwt.return (Review.Refused Name_missing)
  else
    match Review.check opinion with
    | None -> Lwt.return (Review.Refused Text_too_long)
    | Some opinion -> (
      match%lwt
        Review_db.publish myid place opinion ~kept_photos ~daily_limit:20
      with
      | None -> Lwt.return (Review.Refused Too_many_today)
      | Some (review, dropped) ->
          let%lwt () = Lwt_list.iter_s Photo_file.delete dropped in
          let%lwt news = news place (Published review) in
          Lwt.return (Review.Accepted news)
    )

let%server deleted place id files =
  let%lwt () = Lwt_list.iter_s Photo_file.delete files in
  news place (Deleted id)

let%rpc delete myid (place : Osm_id.t) : Review.news option Lwt.t =
  match%lwt Review_db.delete myid place with
  | Some (id, files) -> Lwt.map Option.some (deleted place id files)
  | None -> Lwt.return_none

let%server tell_deletion (place, id) =
  try%lwt Lwt.map ignore (news place (Review.Deleted id))
  with e -> Error_report.log e; Lwt.return_unit

let%server delete_of_anybody id =
  match%lwt Review_db.delete_of_anybody id with
  | Some (place, files) -> Lwt.map ignore (deleted place id files)
  | None -> Lwt.return_unit

let%server add_file myid place file =
  let%lwt is_added =
    try%lwt Review_db.add_photo myid place file
    with e ->
      let%lwt () = Photo_file.delete file in
      Lwt.reraise e
  in
  if is_added
  then news_of_user myid place
  else
    let%lwt () = Photo_file.delete file in
    Lwt.return_none

let%server add_photo myid () (place, (_, picture)) =
  if%lwt Review_db.has_room_for_photo myid place
  then
    match%lwt
      Photo_file.store (Eliom.Request_info.get_tmp_filename picture)
    with
    | Some file -> add_file myid place file
    | None -> Lwt.return_none
  else Lwt.return_none

let%server () =
  Eliom.Registration.Ocaml.register ~service:Review_services.add_photo_service
    (Os.Session.connected_fun add_photo)

let%client add_photo place file =
  Ot.Picture_uploader.ocaml_service_upload
    ~service:Review_services.add_photo_service ~arg:place file
