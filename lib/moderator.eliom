let%server is_moderator userid =
  let%lwt group = Os.Group.group_of_name "admin" in
  Os.Group.in_group ~group ~userid ()

let%server check userid =
  if%lwt is_moderator userid
  then Lwt.return_unit
  else Lwt.fail Os.Session.Permission_denied

let%rpc am_i myid_o () : bool Lwt.t =
  Option.fold myid_o ~none:Lwt.return_false ~some:is_moderator
