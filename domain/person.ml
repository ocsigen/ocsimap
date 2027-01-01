type t =
  { first_name : string
  ; last_name : string
  ; picture : string option
  ; tint : Tint.t
  }
[@@deriving json]

let full_name {first_name; last_name; _} = first_name ^ " " ^ last_name

let first_character = function
  | "" -> ""
  | name ->
      let length = Uchar.utf_decode_length (String.get_utf_8_uchar name 0) in
      String.sub name 0 length

let initials {first_name; last_name; _} =
  first_character first_name ^ first_character last_name
