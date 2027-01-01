open Ocsimap_domain
open Os.Db

let symbol = Column.decode "symbol" Saved_list.symbol_of_string
let tint = Column.decode "colour" Tint.of_string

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
      (Place_db.saved_by userid)
  in
  let places_of id =
    List.filter_map
      (fun (listid, place) -> if Int64.equal listid id then Some place else None)
      saved
  in
  Lwt.return
    (List.map
       (fun (id, name, symbol_name, tint_name) ->
         { Saved_list.id
         ; look = {name; symbol = symbol symbol_name; tint = tint tint_name}
         ; places = places_of id
         }
       )
       lists
    )

let containing userid place =
  let osm = Osm_id.to_string place in
  full_transaction_block (fun dbh ->
      [%pgsql
        dbh
          "SELECT listid FROM ocsimap.list JOIN ocsimap.list_item USING \
           (listid) WHERE userid = $userid AND osm = $osm"]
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

let add userid id place =
  let osm = Osm_id.to_string place in
  let%lwt added =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "INSERT INTO ocsimap.list_item (listid, osm) SELECT listid, \
             place.osm FROM ocsimap.list, ocsimap.place WHERE listid = $id AND \
             userid = $userid AND place.osm = $osm ON CONFLICT (listid, osm) \
             DO UPDATE SET osm = EXCLUDED.osm RETURNING listid"]
    )
  in
  if List.is_empty added then Lwt.fail No_such_resource else Lwt.return_unit

let remove userid id place =
  let osm = Osm_id.to_string place in
  full_transaction_block (fun dbh ->
      [%pgsql
        dbh
          "DELETE FROM ocsimap.list_item i USING ocsimap.list l WHERE l.listid \
           = i.listid AND i.listid = $id AND userid = $userid AND osm = $osm"]
  )
