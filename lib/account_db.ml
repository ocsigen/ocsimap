open Ocsimap_domain
open Os.Db

type deleted =
  { avatar : string option
  ; photos : string list
  ; reviews : (Osm_id.t * Review.id) list
  }

(* The reviews are locked: a photo is not added in the meantime. *)
let belongings dbh userid =
  let%lwt avatars =
    [%pgsql dbh "SELECT avatar FROM ocsigen_start.users WHERE userid = $userid"]
  in
  let%lwt reviews =
    [%pgsql
      dbh
        "SELECT osm, reviewid FROM ocsimap.review WHERE userid = $userid FOR \
         UPDATE"]
  in
  let%lwt photos =
    [%pgsql
      dbh
        "SELECT file FROM ocsimap.review_photo JOIN ocsimap.review USING \
         (reviewid) WHERE userid = $userid"]
  in
  Lwt.return
    { avatar = Option.join (List.nth_opt avatars 0)
    ; photos
    ; reviews = List.map (fun (osm, id) -> Place_db.id osm, id) reviews
    }

(* The foreign keys delete the rows of the application, and the reports lose
   their author: see ocsimap.sql. *)
let delete userid =
  let deleted = ref {avatar = None; photos = []; reviews = []} in
  let before dbh =
    let%lwt belongings = belongings dbh userid in
    deleted := belongings;
    Lwt.return_unit
  in
  let%lwt () = Os.User.delete ~before userid in
  Lwt.return !deleted
