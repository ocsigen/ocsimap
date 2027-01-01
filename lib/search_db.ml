open Ocsimap_domain
open Os.Db

type scored = {score : float option; found : Suggestion.found}

(* What each search looks for: the names with [words], and those that look like
   [similar]. *)
type search =
  { key : string
  ; words : string  (** For full text search *)
  ; similar : string option
  ; near : Lonlat.t
  ; limit : int64
  }

let places dbh {key; words; similar; near = {lon; lat}; limit} =
  let%lwt rows =
    [%pgsql
      dbh
        "SELECT osm, name, category, address, lon, lat, \
         ocsimap.search_score($key, key, importance, \
         ocsimap.distance(position, point($lon, $lat))) AS score FROM \
         ocsimap.place WHERE NOT gone AND (words @@ $words::text::tsquery OR \
         key %> $?similar) ORDER BY score DESC LIMIT $limit"]
  in
  let found (osm, name, category, area, lon, lat, score) =
    let kind = Suggestion.Place (Place_db.id osm, Place_db.category category) in
    {score; found = {name; area; kind; position = {lon; lat}}}
  in
  Lwt.return (List.map found rows)

let streets dbh {key; words; similar; near = {lon; lat}; limit} =
  let%lwt rows =
    [%pgsql
      dbh
        "SELECT name, postcode, town, lon, lat, ocsimap.search_score($key, \
         key, 0, ocsimap.distance(point(lon, lat), point($lon, $lat))) AS \
         score FROM ocsimap.street WHERE words @@ $words::text::tsquery OR key \
         %> $?similar ORDER BY score DESC LIMIT $limit"]
  in
  let found (name, postcode, town, lon, lat, score) =
    let area = Some (postcode ^ " " ^ town) in
    {score; found = {name; area; kind = Street; position = {lon; lat}}}
  in
  Lwt.return (List.map found rows)

(* The number is searched in the best streets only. *)
let addresses dbh {key; words; similar; near = {lon; lat}; limit} number =
  let%lwt rows =
    [%pgsql
      dbh
        "SELECT s.name, s.postcode, s.town, a.lon, a.lat, score FROM (SELECT \
         streetid, name, postcode, town, ocsimap.search_score($key, key, 1, \
         ocsimap.distance(point(lon, lat), point($lon, $lat))) AS score FROM \
         ocsimap.street WHERE words @@ $words::text::tsquery OR key %> \
         $?similar ORDER BY score DESC LIMIT 200) s JOIN ocsimap.address a \
         USING (streetid) WHERE a.number = $number ORDER BY score DESC LIMIT \
         $limit"]
  in
  let found (street, postcode, town, lon, lat, score) =
    let name = number ^ " " ^ String.uncapitalize_ascii street in
    let area = Some (postcode ^ " " ^ town) in
    {score; found = {name; area; kind = Address; position = {lon; lat}}}
  in
  Lwt.return (List.map found rows)

let towns dbh {key; words; similar; near = {lon; lat}; limit} =
  let%lwt rows =
    [%pgsql
      dbh
        "SELECT name, left(insee, 2), lon, lat, ocsimap.search_score($key, \
         key, importance, ocsimap.distance(point(lon, lat), point($lon, \
         $lat))) AS score FROM ocsimap.town WHERE words @@ \
         $words::text::tsquery OR key %> $?similar ORDER BY score DESC LIMIT \
         $limit"]
  in
  let found (name, department, lon, lat, score) =
    { score
    ; found = {name; area = department; kind = Town; position = {lon; lat}}
    }
  in
  Lwt.return (List.map found rows)

(* [None] if there is no word in [query] *)
let prepare dbh ~near ~limit query =
  match%lwt
    [%pgsql
      dbh
        "SELECT ocsimap.search_key($query), \
         ocsimap.starts_of_words($query)::text"]
  with
  | [(Some key, Some words)] ->
      Lwt.return_some {key; words; similar = None; near; limit}
  | _ -> Lwt.return_none

let prepare_address dbh ~near ~limit query =
  match Suggestion.number query with
  | None -> Lwt.return_none
  | Some (number, street) ->
      let%lwt search = prepare dbh ~near ~limit street in
      Lwt.return (Option.map (fun search -> number, search) search)

let run dbh search address =
  let%lwt addresses =
    match address with
    | None -> Lwt.return []
    | Some (number, street) -> addresses dbh street number
  in
  let%lwt places = places dbh search in
  let%lwt streets = streets dbh search in
  let%lwt towns = towns dbh search in
  Lwt.return (List.concat [addresses; places; streets; towns])

(* Similar names are for the searches that find nothing else. *)
let search dbh query ~near ~limit =
  let with_similar search = {search with similar = Some search.key} in
  let%lwt address = prepare_address dbh ~near ~limit query in
  match%lwt prepare dbh ~near ~limit query with
  | None -> Lwt.return []
  | Some search -> (
    match%lwt run dbh search address with
    | [] ->
        run dbh (with_similar search)
          (Option.map
             (fun (number, street) -> number, with_similar street)
             address
          )
    | found -> Lwt.return found
  )

(* PostgreSQL refuses the others. Nothing has such a long name. *)
let is_text query =
  String.length query <= 200
  && String.is_valid_utf_8 query
  && not (String.contains query '\000')

let find query ~near ~limit =
  let%lwt found =
    if is_text query
    then
      full_transaction_block (fun dbh ->
          search dbh query ~near ~limit:(Int64.of_int limit)
      )
    else Lwt.return []
  in
  let best_first a b = Option.compare Float.compare b.score a.score in
  Lwt.return
    (List.sort best_first found |> List.take limit
    |> List.map (fun {found; _} -> found)
    )

let categories labels query =
  let names = List.map (fun (_, label) -> Some label) labels in
  let%lwt matching =
    if is_text query
    then
      full_transaction_block (fun dbh ->
          [%pgsql
            dbh
              "SELECT label FROM unnest($names::text[]) label WHERE \
               ocsimap.words(label) @@ ocsimap.starts_of_words($query)"]
      )
    else Lwt.return []
  in
  let is_matching (_, label) = List.mem (Some label) matching in
  Lwt.return (List.map fst (List.filter is_matching labels))
