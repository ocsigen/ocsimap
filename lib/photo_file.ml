open Ocsimap_domain

let src = Logs.Src.create "ocsimap:photo"

module Log = (val Logs.src_log src)

let path name = Filename.concat !Ocsimap_config.photo_dir name

let new_name () =
  let secret = Ocsigen_base.Lib.make_cryptographic_safe_string () in
  Digest.to_hex (Digest.string secret) ^ ".jpg"

let format file =
  let%lwt header =
    Lwt_io.with_file ~mode:Input file
      (Lwt_io.read ~count:Picture_format.header_length)
  in
  Lwt.return (Picture_format.of_header header)

(* One conversion at a time, for the memory that it takes *)
let turn = Lwt_mutex.create ()

(* ImageMagick is told the format: it can guess some that read other files. *)
let convert format source destination =
  Lwt_mutex.with_lock turn @@ fun () ->
  Lwt_process.exec ~timeout:30.
    ( ""
    , [| "convert"
       ; "-limit"
       ; "memory"
       ; "256MiB"
       ; "-limit"
       ; "map"
       ; "512MiB"
       ; "-limit"
       ; "disk"
       ; "512MiB"
       ; "-limit"
       ; "time"
       ; "25"
       ; Printf.sprintf "%s:%s[0]" (Picture_format.name format) source
       ; "-auto-orient"
       ; "-resize"
       ; "1600x1600>"
       ; (* Not the colours *)
         "+profile"
       ; "!icc,*"
       ; "+set"
       ; "comment"
       ; "-background"
       ; "white"
       ; "-flatten"
       ; "-interlace"
       ; "Plane"
       ; "-quality"
       ; "85"
       ; "jpeg:" ^ destination
      |]
    )

let delete name =
  try%lwt Lwt_unix.unlink (path name) with
  | Unix.Unix_error (ENOENT, _, _) -> Lwt.return_unit
  | Unix.Unix_error (error, _, _) ->
      Log.err (fun m ->
          m "%s is still there: %s" name (Unix.error_message error)
      );
      Lwt.return_unit

let store source =
  match%lwt format source with
  | None -> Lwt.return_none
  | Some format -> (
      let name = new_name () in
      match%lwt convert format source (path name) with
      | WEXITED 0 -> Lwt.return_some name
      | WEXITED _ | WSIGNALED _ | WSTOPPED _ ->
          Log.warn (fun m -> m "A picture could not be converted");
          let%lwt () = delete name in
          Lwt.return_none
    )
