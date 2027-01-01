open Ocsimap_domain
open Os.Db

let reason = Column.decode "reason" Report.reason_of_string

let add userid review reason ~daily_limit =
  let reason = Report.string_of_reason reason in
  let limit = Int64.of_int daily_limit in
  full_transaction_block (fun dbh ->
      let%lwt count =
        [%pgsql
          dbh
            "SELECT count(*) FROM ocsimap.review_report WHERE userid = $userid \
             AND reviewid <> $review AND date > now() - interval '1 day' \
             HAVING count(*) < $limit"]
      in
      if List.is_empty count
      then Lwt.return_false
      else
        let%lwt () =
          [%pgsql
            dbh
              "INSERT INTO ocsimap.review_report (reviewid, userid, reason) \
               SELECT reviewid, $userid, $reason FROM ocsimap.review WHERE \
               reviewid = $review AND userid <> $userid ON CONFLICT (reviewid, \
               userid) DO UPDATE SET reason = EXCLUDED.reason"]
        in
        Lwt.return_true
  )

let find ~limit =
  let limit = Int64.of_int limit in
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT reviewid, rating, text, current_date - review.date::date, \
             review.userid, firstname, lastname, avatar, ARRAY(SELECT file \
             FROM ocsimap.review_photo p WHERE p.reviewid = review.reviewid \
             ORDER BY photoid), osm, place.name, reasons, last FROM (SELECT \
             reviewid, min(reportid) AS first, max(reportid) AS last, \
             array_agg(reason ORDER BY reportid) AS reasons FROM \
             ocsimap.review_report GROUP BY reviewid) AS reported JOIN \
             ocsimap.review USING (reviewid) JOIN ocsigen_start.users USING \
             (userid) JOIN ocsimap.place USING (osm) ORDER BY first LIMIT \
             $limit"]
    )
  in
  Lwt.return
    (List.map
       (fun ( id
            , rating
            , text
            , days
            , userid
            , first_name
            , last_name
            , picture
            , photos
            , osm
            , place_name
            , reasons
            , last
            ) ->
         { Report.review =
             Review_db.review
               ( id
               , rating
               , text
               , days
               , userid
               , first_name
               , last_name
               , picture
               , photos
               )
         ; place = Place_db.id osm
         ; place_name
         ; reasons =
             List.map reason
               (List.filter_map Fun.id (Option.value reasons ~default:[]))
         ; last = Column.decode "report" Fun.id last
         }
       )
       rows
    )

let forget review ~until =
  full_transaction_block (fun dbh ->
      [%pgsql
        dbh
          "DELETE FROM ocsimap.review_report WHERE reviewid = $review AND \
           reportid <= $until"]
  )
