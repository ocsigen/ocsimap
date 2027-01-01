open%server Ocsimap_domain

let%server first_lists () =
  [ {Saved_list.name = [%i18n S.favourites]; symbol = Heart; tint = Pink}
  ; {name = [%i18n S.to_visit]; symbol = Flag; tint = Orange}
  ]

let%rpc get myid () : Saved_list.t list Lwt.t =
  match%lwt Saved_list_db.of_user myid with
  | _ :: _ as lists -> Lwt.return lists
  | [] ->
      let create look =
        let%lwt _ = Saved_list_db.create myid look in
        Lwt.return_unit
      in
      let%lwt () = Lwt_list.iter_s create (first_lists ()) in
      Saved_list_db.of_user myid

let%rpc create myid (look : Saved_list.look) : Saved_list.id option Lwt.t =
  match Saved_list.check look with
  | None -> Lwt.return_none
  | Some look -> Saved_list_db.create myid look

let%rpc change myid (id : Saved_list.id) (look : Saved_list.look) : bool Lwt.t =
  match Saved_list.check look with
  | None -> Lwt.return_false
  | Some look -> Saved_list_db.change myid id look

let%rpc delete myid (id : Saved_list.id) : unit Lwt.t =
  Saved_list_db.delete myid id

let%rpc add myid (id : Saved_list.id) (place : Osm_id.t) : unit Lwt.t =
  Saved_list_db.add myid id place

let%rpc remove myid (id : Saved_list.id) (place : Osm_id.t) : unit Lwt.t =
  Saved_list_db.remove myid id place
