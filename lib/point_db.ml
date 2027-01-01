open Ocsimap_domain
open Os.Db

let find userid position =
  let ({Lonlat.lon; lat} as position) = Lonlat.rounded position in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT (SELECT name FROM ocsimap.point_name WHERE userid = \
             $?userid AND lon = $lon AND lat = $lat), \
             ocsimap.nearest_address(point($lon, $lat))"]
    )
  in
  match rows with
  | (name, address) :: _ ->
      Lwt.return {Point.position; name; map_name = None; address}
  | [] -> Lwt.fail No_such_resource

let change_name userid {Point.position; name; _} =
  let {Lonlat.lon; lat} = Lonlat.rounded position in
  full_transaction_block (fun dbh ->
      match name with
      | None ->
          [%pgsql
            dbh
              "DELETE FROM ocsimap.point_name WHERE userid = $userid AND lon = \
               $lon AND lat = $lat"]
      | Some name ->
          [%pgsql
            dbh
              "INSERT INTO ocsimap.point_name (userid, lon, lat, name) VALUES \
               ($userid, $lon, $lat, $name) ON CONFLICT (userid, lon, lat) DO \
               UPDATE SET name = EXCLUDED.name"]
  )

let saved_by userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT listid, date, lon, lat, (SELECT name FROM \
             ocsimap.point_name n WHERE n.userid = l.userid AND n.lon = p.lon \
             AND n.lat = p.lat), ocsimap.nearest_address(point(lon, lat)) FROM \
             ocsimap.list l JOIN ocsimap.list_point p USING (listid) WHERE \
             userid = $userid ORDER BY date DESC, lon, lat"]
    )
  in
  let point (listid, date, lon, lat, name, address) =
    ( listid
    , Column.instant date
    , {Point.position = {lon; lat}; name; map_name = None; address} )
  in
  Lwt.return (List.map point rows)
