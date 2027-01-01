open Ocsimap_domain

let titles () =
  let check ?map_name expected ~name ~address =
    let point =
      {Point.position = {lon = 2.; lat = 48.}; name; map_name; address}
    in
    Alcotest.(check (pair string (option string)))
      "title and detail" expected
      (Point.title point, Point.detail point)
  in
  check
    ("Home", Some "1 rue Basse")
    ~name:(Some "Home") ~address:(Some "1 rue Basse");
  check
    ("Home", Some "1 rue Basse")
    ~name:(Some "Home") ~map_name:"Café" ~address:(Some "1 rue Basse");
  check
    ("Café", Some "1 rue Basse")
    ~name:None ~map_name:"Café" ~address:(Some "1 rue Basse");
  check ("1 rue Basse", None) ~name:None ~address:(Some "1 rue Basse");
  check ("48.00000,2.00000", None) ~name:None ~address:None

let names () =
  let check message expected name =
    let point =
      { Point.position = {lon = 2.; lat = 48.}
      ; name = Some name
      ; map_name = None
      ; address = None
      }
    in
    Alcotest.(check (option (option string)))
      message expected
      (Option.map (fun {Point.name; _} -> name) (Point.check point))
  in
  check "without spaces around" (Some (Some "Chez Zoé")) " Chez Zoé ";
  check "empty" (Some None) "  ";
  check "too long" None (String.make (Point.longest_name + 1) 'a')

let suite =
  ( "Point"
  , [ Alcotest.test_case "titles" `Quick titles
    ; Alcotest.test_case "names" `Quick names
    ] )
