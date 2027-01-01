type kind = Home | Work [@@deriving json]
type t = {kind : kind; address : string; position : Lonlat.t} [@@deriving json]

let kinds = [Home; Work]
let string_of_kind = function Home -> "home" | Work -> "work"

let kind_of_string string =
  List.find_opt (fun kind -> String.equal (string_of_kind kind) string) kinds

let find kind = List.find_opt (fun address -> address.kind = kind)
