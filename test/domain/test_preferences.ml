open Ocsimap_domain

let strings all to_string of_string () =
  List.iter
    (fun value ->
      let string = to_string value in
      Alcotest.(check bool) string true (of_string string = Some value)
    )
    all

let changes () =
  let {Preferences.theme; mode} =
    List.fold_right Preferences.apply [Theme Dark; Mode Cycling]
      Preferences.default
  in
  Alcotest.(check bool) "both are kept" true (theme = Dark && mode = Cycling)

let suite =
  ( "Preferences"
  , [ Alcotest.test_case "changes" `Quick changes
    ; Alcotest.test_case "themes in the database" `Quick
        Preferences.(strings themes string_of_theme theme_of_string)
    ; Alcotest.test_case "travel modes in the database" `Quick
        Travel_mode.(strings all to_string of_string)
    ] )
