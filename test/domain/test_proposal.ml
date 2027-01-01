open Ocsimap_domain

let merit = function
  | Proposal.Recommended -> "recommended"
  | Shortest -> "shortest"
  | Other -> "other"

let test_merits () =
  let route metres =
    { Route.duration = Duration.of_seconds 60.
    ; length = Distance.of_metres metres
    ; path = []
    }
  in
  let check name expected recommended others =
    Alcotest.(check (list string))
      name expected
      (Proposal.propose ~recommended:(route recommended) (List.map route others)
      |> Selection.to_list
      |> List.map (fun {Proposal.merit = m; _} -> merit m)
      )
  in
  check "shorter" ["recommended"; "other"; "shortest"] 3. [4.; 2.];
  check "as short" ["recommended"; "other"] 2. [2.];
  check "two as short" ["recommended"; "other"; "other"] 3. [2.; 2.]

let suite = "Proposal", [Alcotest.test_case "merits" `Quick test_merits]
