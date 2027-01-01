open Ocsimap_domain
open Os.Db

let theme = Column.decode "theme" Preferences.theme_of_string
let mode = Column.decode "travel mode" Travel_mode.of_string

let find userid =
  let%lwt rows =
    full_transaction_block (fun dbh ->
        [%pgsql
          dbh
            "SELECT theme, mode FROM ocsimap.preferences WHERE userid = $userid"]
    )
  in
  let default = Preferences.default in
  match rows with
  | [] -> Lwt.return default
  | (chosen_theme, chosen_mode) :: _ ->
      Lwt.return
        { Preferences.theme =
            Option.fold chosen_theme ~none:default.theme ~some:theme
        ; mode = Option.fold chosen_mode ~none:default.mode ~some:mode
        }

let change userid = function
  | Preferences.Theme theme ->
      let theme = Preferences.string_of_theme theme in
      full_transaction_block (fun dbh ->
          [%pgsql
            dbh
              "INSERT INTO ocsimap.preferences (userid, theme) VALUES \
               ($userid, $theme) ON CONFLICT (userid) DO UPDATE SET theme = \
               EXCLUDED.theme"]
      )
  | Mode mode ->
      let mode = Travel_mode.to_string mode in
      full_transaction_block (fun dbh ->
          [%pgsql
            dbh
              "INSERT INTO ocsimap.preferences (userid, mode) VALUES ($userid, \
               $mode) ON CONFLICT (userid) DO UPDATE SET mode = EXCLUDED.mode"]
      )
