open Ocsimap_domain
open Os.Db

let rating = Column.decode "rating" Rating.of_int

let review (id, rating_, text, days, userid, first_name, last_name, picture) =
  { Review.id
  ; author =
      {Person.first_name; last_name; picture; tint = Tint.of_userid userid}
  ; age = Elapsed.of_days (Option.fold days ~none:0 ~some:Int32.to_int)
  ; opinion = {rating = rating (Int32.to_int rating_); text}
  }

let select ?author place ~offset ~limit =
  let osm = Osm_id.to_string place in
  let offset = Int64.of_int offset and limit = Int64.of_int limit in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT reviewid, rating, text, current_date - date::date, userid, \
             firstname, lastname, avatar FROM ocsimap.review JOIN \
             ocsigen_start.users USING (userid) WHERE osm = $osm AND userid = \
             coalesce($?author, userid) ORDER BY date DESC, reviewid DESC \
             LIMIT $limit OFFSET $offset"]
    )
  in
  Lwt.return (List.map review rows)

let find place ~offset ~limit = select place ~offset ~limit

let written_by author place =
  let%lwt reviews = select ~author place ~offset:0 ~limit:1 in
  Lwt.return (List.nth_opt reviews 0)

let publish userid place {Review.rating; text} ~daily_limit =
  let osm = Osm_id.to_string place in
  let rating = Int32.of_int (Rating.to_int rating) in
  let limit = Int64.of_int daily_limit in
  let%lwt published =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "INSERT INTO ocsimap.review (userid, osm, rating, text) SELECT \
             $userid, $osm, $rating, $?text WHERE (SELECT count(*) FROM \
             ocsimap.review WHERE userid = $userid AND osm <> $osm AND date > \
             now() - interval '1 day') < $limit ON CONFLICT (osm, userid) DO \
             UPDATE SET rating = EXCLUDED.rating, text = EXCLUDED.text, date = \
             EXCLUDED.date RETURNING reviewid"]
    )
  in
  if List.is_empty published then Lwt.return_none else written_by userid place

let delete userid place =
  let osm = Osm_id.to_string place in
  let%lwt deleted =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "DELETE FROM ocsimap.review WHERE userid = $userid AND osm = $osm \
             RETURNING reviewid"]
    )
  in
  Lwt.return (List.nth_opt deleted 0)
