type t = {position : Lonlat.t; name : string option; address : string option}
[@@deriving json]

let title {position; name; address} =
  match name, address with
  | Some title, _ | None, Some title -> title
  | None, None -> Lonlat.to_string position

let detail {name; address; _} = if Option.is_some name then address else None
let longest_name = 60

let check ({name; _} as point) =
  match String.trim (Option.value name ~default:"") with
  | "" -> Some {point with name = None}
  | name when Characters.count name > longest_name -> None
  | name -> Some {point with name = Some name}
