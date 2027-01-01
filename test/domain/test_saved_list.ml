open Ocsimap_domain

let check () =
  let checked name =
    Option.map
      (fun {Saved_list.name; _} -> name)
      (Saved_list.check {name; symbol = Heart; tint = Pink})
  in
  let test message expected name =
    Alcotest.(check (option string)) message expected (checked name)
  in
  test "without spaces around" (Some "À visiter") "  À visiter ";
  test "empty" None "   ";
  let longest = String.concat "" (List.init 40 (fun _ -> "é")) in
  test "as long as possible" (Some longest) longest;
  test "too long" None (longest ^ "e")

let strings () =
  List.iter
    (fun symbol ->
      let string = Saved_list.string_of_symbol symbol in
      Alcotest.(check bool)
        string true
        (Saved_list.symbol_of_string string = Some symbol)
    )
    Saved_list.symbols

let marked () =
  let place number =
    { Place.id = {element = Node; id = number}
    ; name = Int64.to_string number
    ; category = Cafe
    ; position = {lon = 0.; lat = 0.}
    ; address = None
    ; rating = None
    }
  in
  let list id places =
    { Saved_list.id
    ; look = {name = ""; symbol = Heart; tint = Pink}
    ; places = List.map place places
    }
  in
  Alcotest.(check (list string))
    "a place of two lists comes once" ["1"; "2"; "3"]
    (List.map
       (fun (_, {Place.name; _}) -> name)
       (Saved_list.marked [list 1L [2L; 1L]; list 2L [3L; 2L]; list 3L []])
    )

let suite =
  ( "Saved_list"
  , [ Alcotest.test_case "name" `Quick check
    ; Alcotest.test_case "symbols in the database" `Quick strings
    ; Alcotest.test_case "all the places" `Quick marked
    ] )
