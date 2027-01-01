open Ocsimap_domain

let test_selection () =
  let selection = {Selection.before = []; selected = 'a'; after = ['b'; 'c']} in
  let check rank expected =
    let selected = Selection.select rank selection in
    Alcotest.(check (pair int char))
      (string_of_int rank) expected
      (Selection.rank selected, selected.selected);
    Alcotest.(check (list char))
      "same choices" ['a'; 'b'; 'c']
      (Selection.to_list selected)
  in
  check 2 (2, 'c');
  check 3 (0, 'a');
  check (-1) (0, 'a');
  let others =
    List.map
      (fun rank ->
        let selected =
          Selection.select_other rank (Selection.select 1 selection)
        in
        selected.selected
      )
      [0; 1; 2]
  in
  Alcotest.(check (list char)) "others" ['a'; 'c'; 'b'] others

let suite = "Selection", [Alcotest.test_case "select" `Quick test_selection]
