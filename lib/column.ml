let decode what of_string string =
  match of_string string with
  | Some value -> value
  | None ->
      failwith (Printf.sprintf "Unknown %s in the database: %S" what string)
