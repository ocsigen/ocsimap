open Ocsimap_domain
open Os.Db

let find ({Lonlat.lon; lat} as position) =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql dbh "SELECT ocsimap.nearest_address(point($lon, $lat))"]
    )
  in
  Lwt.return {Point.position; address = Option.join (List.nth_opt rows 0)}

let saved_by userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT listid, date, lon, lat, ocsimap.nearest_address(point(lon, \
             lat)) FROM ocsimap.list JOIN ocsimap.list_point USING (listid) \
             WHERE userid = $userid ORDER BY date DESC, lon, lat"]
    )
  in
  let point (listid, date, lon, lat, address) =
    listid, Column.instant date, {Point.position = {lon; lat}; address}
  in
  Lwt.return (List.map point rows)
