(* Each line starts with a record separator. *)
let json line =
  match String.split_on_char '\030' line with [_; json] -> json | _ -> line

let import number line =
  match
    Ocsimap_import.Osm_feature.to_copy (Yojson.Safe.from_string (json line))
  with
  | place -> Option.iter print_endline place
  | exception
      (Yojson.Json_error message | Yojson.Safe.Util.Type_error (message, _)) ->
      Printf.eprintf "Line %d: %s\n" number message;
      exit 1

let () =
  let lines = Seq.of_dispenser (fun () -> In_channel.input_line stdin) in
  Seq.iteri (fun index line -> import (index + 1) line) lines
