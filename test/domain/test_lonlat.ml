open Ocsimap_domain

let rounded () =
  let check position =
    let string = Lonlat.to_string position in
    Alcotest.(check bool)
      string true
      (Option.equal Lonlat.equal
         (Some (Lonlat.rounded position))
         (Lonlat.of_string string)
      )
  in
  check {lon = 2.343_742_9; lat = -48.850_655_1};
  check {lon = 2.277_685; lat = 48.856_698}

let suite = "Lonlat", [Alcotest.test_case "rounded" `Quick rounded]
