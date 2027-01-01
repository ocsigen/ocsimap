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

let find place ~offset ~limit =
  let osm = Osm_id.to_string place in
  let offset = Int64.of_int offset and limit = Int64.of_int limit in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT reviewid, rating, text, current_date - date::date, userid, \
             firstname, lastname, avatar FROM ocsimap.review JOIN \
             ocsigen_start.users USING (userid) WHERE osm = $osm ORDER BY date \
             DESC, reviewid DESC LIMIT $limit OFFSET $offset"]
    )
  in
  Lwt.return (List.map review rows)
