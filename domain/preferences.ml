type theme = System | Light | Dark [@@deriving json]
type t = {theme : theme; mode : Travel_mode.t} [@@deriving json]

let default = {theme = System; mode = Walking}
let themes = [System; Light; Dark]

let string_of_theme = function
  | System -> "system"
  | Light -> "light"
  | Dark -> "dark"

let theme_of_string string =
  List.find_opt
    (fun theme -> String.equal (string_of_theme theme) string)
    themes

type change = Theme of theme | Mode of Travel_mode.t [@@deriving json]

let apply change preferences =
  match change with
  | Theme theme -> {preferences with theme}
  | Mode mode -> {preferences with mode}
