open Ocsimap_domain

let test_numbers () =
  let check expected query =
    Alcotest.(check (option (pair string string)))
      query expected (Suggestion.number query)
  in
  check (Some ("28", "rue de Cluny")) "28 rue de Cluny";
  check (Some ("28", "rue de Cluny")) "28, rue de  Cluny";
  check (Some ("28 bis", "rue de Cluny")) "28 Bis rue de Cluny";
  check (Some ("28 ter", "rue de Cluny")) "28ter, rue de Cluny";
  check None "28";
  check None "28 bis";
  check None "3e arrondissement";
  check None "rue du 4 septembre"

let test_highlight () =
  let check expected query name =
    let parts =
      Option.map
        (fun {Suggestion.before; matching; after} -> [before; matching; after])
        (Suggestion.highlight ~query name)
    in
    Alcotest.(check (option (list string))) query expected parts
  in
  check (Some ["Musée de "; "Clu"; "ny"]) "clu" "Musée de Cluny";
  check None "musee" "Musée de Cluny";
  check None " " "Musée de Cluny"

let suite =
  ( "Suggestion"
  , [ Alcotest.test_case "numbers" `Quick test_numbers
    ; Alcotest.test_case "highlight" `Quick test_highlight
    ] )
