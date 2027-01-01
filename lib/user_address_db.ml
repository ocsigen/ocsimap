open Ocsimap_domain
open Os.Db

type t = {home : Stop.anchor option; work : Stop.anchor option}

let find userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT kind, address, lon, lat FROM ocsimap.user_address WHERE \
             userid = $userid"]
    )
  in
  let add addresses (kind, address, lon, lat) =
    let anchor = Some {Stop.address; position = {lon; lat}} in
    match kind with
    | "home" -> {addresses with home = anchor}
    | "work" -> {addresses with work = anchor}
    | _ ->
        failwith
          (Printf.sprintf "Unknown kind of address in the database: %S" kind)
  in
  Lwt.return (List.fold_left add {home = None; work = None} rows)
