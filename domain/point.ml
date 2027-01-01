type t =
  { position : Lonlat.t
  ; name : string option
  ; map_name : string option
  ; address : string option
  }
[@@deriving json]

let known_name {name; map_name; _} =
  if Option.is_some name then name else map_name

let title ({position; address; _} as point) =
  match known_name point, address with
  | Some title, _ | None, Some title -> title
  | None, None -> Lonlat.to_string position

let detail ({address; _} as point) =
  if Option.is_some (known_name point) then address else None

let longest_name = 60

let check ({name; _} as point) =
  match String.trim (Option.value name ~default:"") with
  | "" -> Some {point with name = None}
  | name when Characters.count name > longest_name -> None
  | name -> Some {point with name = Some name}
