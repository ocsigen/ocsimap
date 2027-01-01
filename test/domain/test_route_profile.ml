open Ocsimap_domain

let test_strings () =
  List.iter
    (fun profile ->
      let string = Route_profile.to_string profile in
      Alcotest.(check (option string))
        string (Some string)
        (Option.map Route_profile.to_string (Route_profile.of_string string))
    )
    Route_profile.all

let suite = "Route_profile", [Alcotest.test_case "in URLs" `Quick test_strings]
