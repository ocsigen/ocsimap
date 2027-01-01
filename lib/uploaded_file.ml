let src = Logs.Src.create "ocsimap:file"

module Log = (val Logs.src_log src)

let delete path =
  try%lwt Lwt_unix.unlink path with
  | Unix.Unix_error (ENOENT, _, _) -> Lwt.return_unit
  | Unix.Unix_error (error, _, _) ->
      Log.err (fun m ->
          m "%s is still there: %s" path (Unix.error_message error)
      );
      Lwt.return_unit
