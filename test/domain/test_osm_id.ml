open Ocsimap_domain

let test_strings () =
  let check expected string =
    Alcotest.(check (option string))
      string expected
      (Option.map Osm_id.to_string (Osm_id.of_string string))
  in
  check (Some "n12345678901") "n12345678901";
  check None "";
  check None "n";
  check None "x12";
  check None "w-12";
  check None "w1/../2"

let suite = "Osm_id", [Alcotest.test_case "in URLs" `Quick test_strings]
