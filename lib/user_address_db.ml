open Ocsimap_domain
open Os.Db

let kind = Column.decode "kind of address" User_address.kind_of_string

let of_user userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT kind, address, lon, lat FROM ocsimap.user_address WHERE \
             userid = $userid ORDER BY kind"]
    )
  in
  let address (kind_name, address, lon, lat) =
    {User_address.kind = kind kind_name; address; position = {lon; lat}}
  in
  Lwt.return (List.map address rows)
