open Ocsimap_domain

let proposals =
  let route metres =
    { Route.duration = Duration.of_seconds 60.
    ; length = Distance.of_metres metres
    ; path = []
    }
  in
  Itinerary.Proposed (Proposal.propose ~recommended:(route 5.) [route 1.])

let check_answer name expected answer =
  let answer =
    match answer with
    | Itinerary.Awaited -> "awaited"
    | Failed No_route -> "no route"
    | Failed Outside_map -> "outside the map"
    | Failed No_data -> "no data"
    | Failed No_position -> "no position"
    | Proposed proposals ->
        Printf.sprintf "proposal %d" (Selection.rank proposals)
  in
  Alcotest.(check string) name expected answer

let check_awaited expected itinerary =
  Alcotest.(check (list string))
    "awaited" expected
    (List.map Route_profile.to_string (Itinerary.awaited itinerary))

let test_answers () =
  let itinerary = Itinerary.start (Cycling Quiet) in
  check_awaited ["walking"; "cycling-quiet"; "driving"] itinerary;
  let itinerary = Itinerary.add (Cycling Quiet) proposals itinerary in
  check_awaited ["walking"; "driving"] itinerary;
  let itinerary =
    itinerary
    |> Itinerary.add Walking (Failed No_route)
    |> Itinerary.add Driving proposals
  in
  check_awaited [] itinerary;
  check_answer "its own settings" "proposal 0"
    (Itinerary.compared itinerary Cycling);
  check_answer "other mode" "no route" (Itinerary.compared itinerary Walking);
  check_awaited ["cycling-fast"] (Itinerary.prefer (Cycling Fast) itinerary)

let test_selection () =
  let itinerary =
    Itinerary.start Driving
    |> Itinerary.add Driving proposals
    |> Itinerary.select_alternative 0
  in
  check_answer "alternative" "proposal 1" (Itinerary.answer itinerary);
  check_answer "a second answer" "proposal 1"
    (Itinerary.answer (Itinerary.add Driving proposals itinerary));
  check_answer "back" "proposal 0"
    (Itinerary.answer (Itinerary.select 0 itinerary));
  check_answer "no choice" "awaited"
    (Itinerary.answer (Itinerary.select 0 (Itinerary.prefer Walking itinerary)))

let suite =
  ( "Itinerary"
  , [ Alcotest.test_case "answers" `Quick test_answers
    ; Alcotest.test_case "selection" `Quick test_selection
    ] )
