type merit = Recommended | Shortest | Other
type t = {merit : merit; route : Route.t; milestone : Lonlat.t option}

let proposal merit ~others route =
  {merit; route; milestone = Route.middle ~others route}

let propose ~recommended routes =
  let alternative ~others ({Route.length; _} as route) =
    let is_longer (other : Route.t) =
      Distance.compare other.length length > 0
    in
    let merit = if List.for_all is_longer others then Shortest else Other in
    proposal merit ~others route
  in
  let rec alternatives before = function
    | [] -> []
    | route :: after ->
        let others = recommended :: List.rev_append before after in
        alternative ~others route :: alternatives (route :: before) after
  in
  { Selection.before = []
  ; selected = proposal Recommended ~others:routes recommended
  ; after = alternatives [] routes
  }
