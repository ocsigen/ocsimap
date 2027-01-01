type element = Node | Way | Relation [@@deriving json]
type t = {element : element; id : int64} [@@deriving json]

let compare : t -> t -> int = Stdlib.compare

let to_string {element; id} =
  let letter =
    match element with Node -> 'n' | Way -> 'w' | Relation -> 'r'
  in
  Printf.sprintf "%c%Ld" letter id

let of_string string =
  let letter, digits = String.cut_first 1 string in
  let element =
    match letter with
    | "n" -> Some Node
    | "w" -> Some Way
    | "r" -> Some Relation
    | _ -> None
  in
  let is_digit = function '0' .. '9' -> true | _ -> false in
  match element with
  | Some element when String.for_all is_digit digits ->
      Option.map (fun id -> {element; id}) (Int64.of_string_opt digits)
  | Some _ | None -> None
