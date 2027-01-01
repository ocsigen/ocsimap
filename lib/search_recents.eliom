open%server Ocsimap_domain

let%server recents =
  Eliom.Reference.eref ~scope:Eliom.Common.default_session_scope
    ~persistent:("ocsimap_recent_searches", [%json: Suggestion.found list])
    []

let%rpc get () : Suggestion.found list Lwt.t = Eliom.Reference.get recents

(* The client program sends what it wants: the session must stay small. *)
let%server is_short {Suggestion.name; area; _} =
  let is_short text = String.length text < 200 in
  is_short name && Option.for_all is_short area

let%rpc add (found : Suggestion.found) : unit Lwt.t =
  let is_other recent = not (Suggestion.equal_found found recent) in
  if is_short found
  then
    Eliom.Reference.modify recents (fun others ->
        List.take 5 (found :: List.filter is_other others)
    )
  else Lwt.return_unit
