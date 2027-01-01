open Ocsimap_domain
open Os.Db

let id = Column.decode "identifier" Osm_id.of_string
let category = Column.decode "category" Category.of_string

let rating average count =
  match average, count with
  | Some average, Some count when count > 0L ->
      Some {Rating.average; count = Int64.to_int count}
  | None, _ | Some _, _ -> None

let place (osm, name, kind, lon, lat, address, average, count) =
  { Place.id = id osm
  ; name
  ; category = category kind
  ; position = {lon; lat}
  ; address
  ; rating = rating average count
  }

let find place_id =
  let osm = Osm_id.to_string place_id in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT osm, name, category, lon, lat, address, opening_hours, \
             website, wheelchair, (SELECT avg(rating)::float8 FROM \
             ocsimap.review r WHERE r.osm = p.osm), (SELECT count(*) FROM \
             ocsimap.review r WHERE r.osm = p.osm) FROM ocsimap.place p WHERE \
             osm = $osm"]
    )
  in
  match rows with
  | [] -> Lwt.return_none
  | ( osm
    , name
    , kind
    , lon
    , lat
    , address
    , opening_hours
    , website
    , wheelchair
    , average
    , count
    )
    :: _ ->
      let opening tag =
        match Opening.of_string tag with
        | Some opening -> Place.Known opening
        | None -> As_written tag
      in
      Lwt.return_some
        ( place (osm, name, kind, lon, lat, address, average, count)
        , { Place.opening = Option.map opening opening_hours
          ; website = Option.bind website Website.of_string
          ; wheelchair = Option.bind wheelchair Wheelchair.of_string
          }
        )

let exists place_id =
  let osm = Osm_id.to_string place_id in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql dbh "SELECT osm FROM ocsimap.place WHERE osm = $osm"]
    )
  in
  Lwt.return (not (List.is_empty rows))

let count_in kind {Bounds.south_west; north_east} =
  let kind = Category.to_string kind in
  let%lwt count =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT count(*) FROM ocsimap.place WHERE NOT gone AND category = \
             $kind AND position <@ box(point(${south_west.lon}, \
             ${south_west.lat}), point(${north_east.lon}, ${north_east.lat}))"]
    )
  in
  match count with
  | [Some count] -> Lwt.return (Int64.to_int count)
  | [] | [None] | _ :: _ :: _ -> Lwt.return 0

let find_in kind {Bounds.south_west; north_east} ~near ~offset ~limit =
  let kind = Category.to_string kind in
  let offset = Int64.of_int offset and limit = Int64.of_int limit in
  let {Lonlat.lon; lat} = near in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT p.osm, name, category, lon, lat, address, reviews.average, \
             reviews.count FROM ocsimap.place p LEFT JOIN (SELECT osm, \
             avg(rating)::float8 AS average, count(*) AS count FROM \
             ocsimap.review GROUP BY osm) reviews ON reviews.osm = p.osm WHERE \
             NOT gone AND category = $kind AND position <@ \
             box(point(${south_west.lon}, ${south_west.lat}), \
             point(${north_east.lon}, ${north_east.lat})) ORDER BY \
             ocsimap.distance(position, point($lon, $lat)), p.osm OFFSET \
             $offset LIMIT $limit"]
    )
  in
  Lwt.return (List.map place rows)

let saved_by userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT listid, p.osm, p.name, category, lon, lat, address, \
             reviews.average, reviews.count FROM ocsimap.list l JOIN \
             ocsimap.list_item i USING (listid) JOIN ocsimap.place p USING \
             (osm) LEFT JOIN (SELECT osm, avg(rating)::float8 AS average, \
             count(*) AS count FROM ocsimap.review GROUP BY osm) reviews USING \
             (osm) WHERE userid = $userid ORDER BY date DESC, osm"]
    )
  in
  Lwt.return
    (List.map
       (fun (listid, osm, name, kind, lon, lat, address, average, count) ->
         listid, place (osm, name, kind, lon, lat, address, average, count)
       )
       rows
    )

let address_at {Lonlat.lon; lat} =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql dbh "SELECT ocsimap.nearest_address(point($lon, $lat))"]
    )
  in
  match rows with
  | [address] -> Lwt.return address
  | [] | _ :: _ :: _ -> Lwt.return_none
