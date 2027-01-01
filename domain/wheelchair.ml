type t = Accessible | Limited | Not_accessible [@@deriving json]

let of_string = function
  | "yes" | "designated" -> Some Accessible
  | "limited" -> Some Limited
  | "no" -> Some Not_accessible
  | _ -> None
