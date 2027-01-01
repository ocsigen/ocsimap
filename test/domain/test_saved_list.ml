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
    Saved_list.Place
      { id = {element = Node; id = number}
      ; name = Int64.to_string number
      ; category = Cafe
      ; position = {lon = 0.; lat = 0.}
      ; address = None
      ; rating = None
      }
  in
  let point address =
    Saved_list.Point
      { position = {lon = 0.; lat = 0.}
      ; name = None
      ; map_name = None
      ; address = Some address
      }
  in
  let list id items =
    {Saved_list.id; look = {name = ""; symbol = Heart; tint = Pink}; items}
  in
  Alcotest.(check (list string))
    "what is in two lists comes once" ["1"; "2"; "3"; "here"]
    (List.map
       (fun (_, item) -> Saved_list.title item)
       (Saved_list.marked
          [ list 1L [point "here"; place 2L; place 1L]
          ; list 2L [place 3L; place 2L; point "here"]
          ; list 3L []
          ]
       )
    )

let suite =
  ( "Saved_list"
  , [ Alcotest.test_case "name" `Quick check
    ; Alcotest.test_case "symbols in the database" `Quick strings
    ; Alcotest.test_case "all the places" `Quick marked
    ] )
