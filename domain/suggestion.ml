type kind = Place of Osm_id.t * Category.t | Street | Address | Town
[@@deriving json]

type found =
  {name : string; area : string option; kind : kind; position : Lonlat.t}
[@@deriving json]

let equal_found a b =
  String.equal a.name b.name
  && Option.equal String.equal a.area b.area
  && a.kind = b.kind
  && Lonlat.equal a.position b.position

type t = Category of Category.t | Found of found [@@deriving json]

let is_digit = function '0' .. '9' -> true | _ -> false
let is_suffix word = List.mem (String.lowercase_ascii word) ["bis"; "ter"]

let number query =
  let words =
    String.map (function ',' -> ' ' | c -> c) query
    |> String.split_on_char ' '
    |> List.filter (( <> ) "")
  in
  match words with
  | [] -> None
  | first :: words ->
      let digits, letters = String.cut_first_while is_digit first in
      let suffix, street =
        match words with
        | word :: street when letters = "" && is_suffix word -> word, street
        | _ -> letters, words
      in
      if digits = "" || street = []
      then None
      else if suffix = ""
      then Some (digits, String.concat " " street)
      else if is_suffix suffix
      then
        Some
          ( digits ^ " " ^ String.lowercase_ascii suffix
          , String.concat " " street
          )
      else None

type highlighted = {before : string; matching : string; after : string}

let highlight ~query name =
  let sub = String.lowercase_ascii (String.trim query) in
  let split first =
    let stop = first + String.length sub in
    { before = String.sub name 0 first
    ; matching = String.sub name first (stop - first)
    ; after = String.sub name stop (String.length name - stop)
    }
  in
  if sub = ""
  then None
  else Option.map split (String.find_first ~sub (String.lowercase_ascii name))
