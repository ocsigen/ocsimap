type failure = No_route | Outside_map | No_data | No_position
type answer = Awaited | Failed of failure | Proposed of Proposal.t Selection.t
type t = {profile : Route_profile.t; answers : (Route_profile.t * answer) list}

let start profile = {profile; answers = []}
let profile {profile; _} = profile
let prefer profile itinerary = {itinerary with profile}

let find {answers; _} profile =
  Option.value (List.assoc_opt profile answers) ~default:Awaited

let is_awaited itinerary profile =
  match find itinerary profile with
  | Awaited -> true
  | Failed _ | Proposed _ -> false

let answer itinerary = find itinerary itinerary.profile

let selected_route itinerary =
  match answer itinerary with
  | Proposed {selected = {route; _}; _} -> Some route
  | Awaited | Failed _ -> None

let compared_profile {profile; _} mode =
  if Route_profile.mode profile = mode
  then profile
  else Route_profile.of_mode mode

let compared itinerary mode = find itinerary (compared_profile itinerary mode)

let awaited itinerary =
  List.map (compared_profile itinerary) Travel_mode.all
  |> List.filter (is_awaited itinerary)

let replace profile answer ({answers; _} as itinerary) =
  { itinerary with
    answers = (profile, answer) :: List.remove_assoc profile answers
  }

let add profile answer itinerary =
  if is_awaited itinerary profile
  then replace profile answer itinerary
  else itinerary

let change_selection change itinerary =
  match answer itinerary with
  | Proposed proposals ->
      replace itinerary.profile (Proposed (change proposals)) itinerary
  | Awaited | Failed _ -> itinerary

let select rank = change_selection (Selection.select rank)
let select_alternative rank = change_selection (Selection.select_other rank)
