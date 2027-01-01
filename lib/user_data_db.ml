open Os.Db

let export userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql dbh "SELECT data FROM ocsimap.user_data WHERE userid = $userid"]
    )
  in
  match rows with
  | [Some data] -> Lwt.return data
  | _ -> Lwt.fail No_such_resource
