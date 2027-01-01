let%client requests = ref 0

let%client answer find =
  let page = Eliom.Client.Page_status.signal () in
  incr requests;
  let request = !requests in
  let%lwt found = find () in
  Lwt.return
    ( if request = !requests && React.S.value page = Active
      then Some found
      else None
    )
