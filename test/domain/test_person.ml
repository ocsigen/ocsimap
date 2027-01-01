open Ocsimap_domain

let test_initials () =
  let check expected first_name last_name =
    Alcotest.(check string)
      (first_name ^ " " ^ last_name)
      expected
      (Person.initials {first_name; last_name; picture = None; tint = Blue})
  in
  check "AL" "Ada" "Lovelace";
  check "ÉG" "Évariste" "Galois";
  check "P" "Plato" ""

let suite = "Person", [Alcotest.test_case "initials" `Quick test_initials]
