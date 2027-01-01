open Ocsimap_domain

let test_hosts () =
  let check expected address =
    Alcotest.(check (option string))
      address expected
      (Option.map Website.host (Website.of_string address))
  in
  check (Some "ocsigen.org") "https://ocsigen.org/tuto";
  check None "javascript:alert(1)";
  check None "https://"

let suite = "Website", [Alcotest.test_case "hosts" `Quick test_hosts]
