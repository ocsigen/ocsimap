type t = {address : string; host : string} [@@deriving json]

let of_string address =
  let host_after scheme =
    if String.starts_with ~prefix:scheme address
    then
      let start = String.length scheme in
      let rest = String.sub address start (String.length address - start) in
      match String.split_on_char '/' rest with
      | "" :: _ | [] -> None
      | host :: _ -> Some host
    else None
  in
  Option.map
    (fun host -> {address; host})
    (List.find_map host_after ["https://"; "http://"])

let to_string {address; _} = address
let host {host; _} = host
