open Ocsimap_domain
open Os.Db

let rating = Column.decode "rating" Rating.of_int

let person userid first_name last_name picture =
  {Person.first_name; last_name; picture; tint = Tint.of_userid userid}

let review
    (id, rating_, text, days, userid, first_name, last_name, picture, photos) =
  { Review.id
  ; author = person userid first_name last_name picture
  ; age = Elapsed.of_days (Option.fold days ~none:0 ~some:Int32.to_int)
  ; opinion = {rating = rating (Int32.to_int rating_); text}
  ; photos = List.filter_map Fun.id (Option.value photos ~default:[])
  }

let select ?author dbh place ~offset ~limit =
  let osm = Osm_id.to_string place in
  let offset = Int64.of_int offset and limit = Int64.of_int limit in
  let%lwt rows =
    [%pgsql
      dbh
        "SELECT reviewid, rating, text, current_date - date::date, userid, \
         firstname, lastname, avatar, ARRAY(SELECT file FROM \
         ocsimap.review_photo p WHERE p.reviewid = review.reviewid ORDER BY \
         photoid) FROM ocsimap.review JOIN ocsigen_start.users USING (userid) \
         WHERE osm = $osm AND userid = coalesce($?author, userid) ORDER BY \
         date DESC, reviewid DESC LIMIT $limit OFFSET $offset"]
  in
  Lwt.return (List.map review rows)

let find place ~offset ~limit =
  full_transaction_block (fun dbh -> select dbh place ~offset ~limit)

let written_by_in dbh author place =
  let%lwt reviews = select dbh ~author place ~offset:0 ~limit:1 in
  Lwt.return (List.nth_opt reviews 0)

let written_by author place =
  full_transaction_block (fun dbh -> written_by_in dbh author place)

let publish userid place {Review.rating; text} ~kept_photos ~daily_limit =
  let osm = Osm_id.to_string place in
  let rating = Int32.of_int (Rating.to_int rating) in
  let limit = Int64.of_int daily_limit in
  let kept = List.map Option.some kept_photos in
  full_transaction_block (fun dbh ->
      match%lwt
        [%pgsql
          dbh
            "INSERT INTO ocsimap.review (userid, osm, rating, text) SELECT \
             $userid, $osm, $rating, $?text WHERE (SELECT count(*) FROM \
             ocsimap.review WHERE userid = $userid AND osm <> $osm AND date > \
             now() - interval '1 day') < $limit ON CONFLICT (osm, userid) DO \
             UPDATE SET rating = EXCLUDED.rating, text = EXCLUDED.text, date = \
             EXCLUDED.date RETURNING reviewid"]
      with
      | [] -> Lwt.return_none
      | id :: _ ->
          let%lwt dropped =
            [%pgsql
              dbh
                "DELETE FROM ocsimap.review_photo WHERE reviewid = $id AND \
                 file <> ALL ($kept) RETURNING file"]
          in
          let%lwt review = written_by_in dbh userid place in
          Lwt.return (Option.map (fun review -> review, dropped) review)
  )

(* Nobody else changes the review until the end of the transaction. *)
let lock dbh userid osm =
  let%lwt ids =
    [%pgsql
      dbh
        "SELECT reviewid FROM ocsimap.review WHERE userid = $userid AND osm = \
         $osm FOR UPDATE"]
  in
  Lwt.return (List.nth_opt ids 0)

let remove dbh id =
  let%lwt files =
    [%pgsql
      dbh "DELETE FROM ocsimap.review_photo WHERE reviewid = $id RETURNING file"]
  in
  let%lwt () = [%pgsql dbh "DELETE FROM ocsimap.review WHERE reviewid = $id"] in
  Lwt.return files

let delete userid place =
  let osm = Osm_id.to_string place in
  full_transaction_block (fun dbh ->
      match%lwt lock dbh userid osm with
      | None -> Lwt.return_none
      | Some id ->
          let%lwt files = remove dbh id in
          Lwt.return_some (id, files)
  )

let delete_of_anybody id =
  full_transaction_block (fun dbh ->
      match%lwt
        [%pgsql
          dbh "SELECT osm FROM ocsimap.review WHERE reviewid = $id FOR UPDATE"]
      with
      | [] -> Lwt.return_none
      | osm :: _ ->
          let%lwt files = remove dbh id in
          Lwt.return_some (Place_db.id osm, files)
  )

let photos place ~limit =
  let osm = Osm_id.to_string place in
  let limit = Int64.of_int limit in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT file, userid, firstname, lastname, avatar FROM \
             ocsimap.review_photo JOIN ocsimap.review USING (reviewid) JOIN \
             ocsigen_start.users USING (userid) WHERE osm = $osm ORDER BY \
             photoid DESC LIMIT $limit"]
    )
  in
  Lwt.return
    (List.map
       (fun (file, userid, first_name, last_name, picture) ->
         {Photo.file; author = person userid first_name last_name picture}
       )
       rows
    )

let has_room_for_photo userid place =
  let osm = Osm_id.to_string place in
  let most = Int64.of_int Review.most_photos in
  let%lwt ids =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT reviewid FROM ocsimap.review WHERE userid = $userid AND \
             osm = $osm AND (SELECT count(*) FROM ocsimap.review_photo p WHERE \
             p.reviewid = review.reviewid) < $most"]
    )
  in
  Lwt.return (not (List.is_empty ids))

let add_photo userid place file =
  let osm = Osm_id.to_string place in
  let most = Int64.of_int Review.most_photos in
  full_transaction_block (fun dbh ->
      match%lwt lock dbh userid osm with
      | None -> Lwt.return_false
      | Some id ->
          let%lwt added =
            [%pgsql
              dbh
                "INSERT INTO ocsimap.review_photo (reviewid, file) SELECT $id, \
                 $file WHERE (SELECT count(*) FROM ocsimap.review_photo WHERE \
                 reviewid = $id) < $most RETURNING photoid"]
          in
          Lwt.return (not (List.is_empty added))
  )
