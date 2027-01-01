open Ocsimap_domain

let test_strings () =
  let check expected string =
    Alcotest.(check (option string))
      string expected
      (Option.map Endpoint.to_string (Endpoint.of_string string))
  in
  List.iter
    (fun string -> check (Some string) string)
    ["w56640163"; "48.85066,2.34374"; "home"; "work"; "here"];
  check None "elsewhere"

let suite = "Endpoint", [Alcotest.test_case "in URLs" `Quick test_strings]
