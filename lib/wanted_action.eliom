open%shared Ocsimap_domain

type%shared t = Save of Osm_id.t | Review of Osm_id.t [@@deriving json]

let%server wanted : t option Eliom.Reference.Volatile.eref =
  Eliom.Reference.Volatile.eref ~scope:Os.Session.user_indep_session_scope None

let%rpc want (action : t option) : unit Lwt.t =
  Eliom.Reference.Volatile.set wanted action;
  Lwt.return_unit

let%server is_wanted action =
  match Os.Current_user.Opt.get_current_user () with
  | Some user when Os.User.is_complete user ->
      Eliom.Reference.Volatile.get wanted = Some action
  | Some _ | None -> false

let%client forget () = Error_report.catch (fun () -> want None)

let%client sign_in action ~title ~reason =
  let%lwt () = want (Some action) in
  let%lwt contents = Sign_in.contents reason in
  Popup.show ~onclose:forget ~title (fun _ -> contents)
