open Ocsimap_domain
open Os.Db

let symbol = Column.decode "symbol" Saved_list.symbol_of_string
let tint = Column.decode "colour" Tint.of_string

let saved_by userid =
  let%lwt places, points =
    Lwt.both (Place_db.saved_by userid) (Point_db.saved_by userid)
  in
  let item make (listid, date, saved) = listid, date, make saved in
  let last_first (_, a, _) (_, b, _) = CalendarLib.Calendar.compare b a in
  Lwt.return
    (List.merge last_first
       (List.map (item (fun place -> Saved_list.Place place)) places)
       (List.map (item (fun point -> Saved_list.Point point)) points)
    )

let of_user userid =
  let%lwt lists, saved =
    Lwt.both
      (full_transaction_block (fun dbh ->
           [%pgsql
             dbh
               "SELECT listid, name, symbol, tint FROM ocsimap.list WHERE \
                userid = $userid ORDER BY listid"]
       )
      )
      (saved_by userid)
  in
  let items_of id =
    List.filter_map
      (fun (listid, _, item) ->
        if Int64.equal listid id then Some item else None
      )
      saved
  in
  Lwt.return
    (List.map
       (fun (id, name, symbol_name, tint_name) ->
         { Saved_list.id
         ; look = {name; symbol = symbol symbol_name; tint = tint tint_name}
         ; items = items_of id
         }
       )
       lists
    )

let containing userid spot =
  full_transaction_block (fun dbh ->
      match spot with
      | Spot.Place id ->
          let osm = Osm_id.to_string id in
          [%pgsql
            dbh
              "SELECT listid FROM ocsimap.list JOIN ocsimap.list_item USING \
               (listid) WHERE userid = $userid AND osm = $osm"]
      | Point position ->
          let {Lonlat.lon; lat} = Lonlat.rounded position in
          [%pgsql
            dbh
              "SELECT listid FROM ocsimap.list JOIN ocsimap.list_point USING \
               (listid) WHERE userid = $userid AND lon = $lon AND lat = $lat"]
  )

let create userid {Saved_list.name; symbol; tint} =
  let symbol = Saved_list.string_of_symbol symbol in
  let tint = Tint.to_string tint in
  let%lwt created =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "INSERT INTO ocsimap.list (userid, name, symbol, tint) VALUES \
             ($userid, $name, $symbol, $tint) ON CONFLICT DO NOTHING RETURNING \
             listid"]
    )
  in
  Lwt.return (List.nth_opt created 0)

let change userid id {Saved_list.name; symbol; tint} =
  let symbol = Saved_list.string_of_symbol symbol in
  let tint = Tint.to_string tint in
  let%lwt changed =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "UPDATE ocsimap.list SET name = $name, symbol = $symbol, tint = \
             $tint WHERE listid = $id AND userid = $userid AND NOT EXISTS \
             (SELECT FROM ocsimap.list WHERE userid = $userid AND name = $name \
             AND listid <> $id) RETURNING listid"]
    )
  in
  Lwt.return (not (List.is_empty changed))

let delete userid id =
  full_transaction_block (fun dbh ->
      [%pgsql
        dbh "DELETE FROM ocsimap.list WHERE listid = $id AND userid = $userid"]
  )

let add userid id spot =
  let%lwt added =
    full_transaction_block (fun dbh ->
        match spot with
        | Spot.Place place ->
            let osm = Osm_id.to_string place in
            [%pgsql
              dbh
                "INSERT INTO ocsimap.list_item (listid, osm) SELECT listid, \
                 place.osm FROM ocsimap.list, ocsimap.place WHERE listid = $id \
                 AND userid = $userid AND place.osm = $osm ON CONFLICT \
                 (listid, osm) DO UPDATE SET osm = EXCLUDED.osm RETURNING \
                 listid"]
        | Point position ->
            let {Lonlat.lon; lat} = Lonlat.rounded position in
            [%pgsql
              dbh
                "INSERT INTO ocsimap.list_point (listid, lon, lat) SELECT \
                 listid, $lon, $lat FROM ocsimap.list WHERE listid = $id AND \
                 userid = $userid ON CONFLICT (listid, lon, lat) DO UPDATE SET \
                 lon = EXCLUDED.lon RETURNING listid"]
    )
  in
  if List.is_empty added then Lwt.fail No_such_resource else Lwt.return_unit

let remove userid id spot =
  full_transaction_block (fun dbh ->
      match spot with
      | Spot.Place place ->
          let osm = Osm_id.to_string place in
          [%pgsql
            dbh
              "DELETE FROM ocsimap.list_item i USING ocsimap.list l WHERE \
               l.listid = i.listid AND i.listid = $id AND userid = $userid AND \
               osm = $osm"]
      | Point position ->
          let {Lonlat.lon; lat} = Lonlat.rounded position in
          [%pgsql
            dbh
              "DELETE FROM ocsimap.list_point p USING ocsimap.list l WHERE \
               l.listid = p.listid AND p.listid = $id AND userid = $userid AND \
               lon = $lon AND lat = $lat"]
  )
