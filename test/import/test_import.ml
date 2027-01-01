let feature ?(id = "n42") ?(geometry = {|[2.5, 48.5]|}) properties =
  Yojson.Safe.from_string
    (Printf.sprintf
       {|{"id": "%s", "geometry": {"coordinates": %s}, "properties": %s}|} id
       geometry properties
    )

let check name expected feature =
  Alcotest.(check (option string))
    name
    (Option.map (String.concat "\t") expected)
    (Ocsimap_import.Osm_feature.to_copy feature)

let cafe = {|{"name": "Chez Ada", "amenity": "cafe"}|}
let position = ["2.5000000"; "48.5000000"]
let nothing_known = ["\\N"; "\\N"; "\\N"; "\\N"; "0.000"]

let test_places () =
  check "node"
    (Some (["n42"; "Chez Ada"; "cafe"] @ position @ nothing_known))
    (feature cafe);
  check "no name" None (feature {|{"amenity": "cafe"}|});
  check "other category" None (feature {|{"name": "A", "amenity": "bank"}|});
  check "private" None
    (feature {|{"name": "A", "leisure": "garden", "access": "private"}|})

(* osmium numbers the areas made from ways and relations *)
let test_areas () =
  let geometry = {|[[[[2, 48], [3, 48], [3, 49], [2, 49], [2, 48]]]]|} in
  let area osm = Some ([osm; "Chez Ada"; "cafe"] @ position @ nothing_known) in
  check "way" (area "w21") (feature ~id:"a42" ~geometry cafe);
  check "relation" (area "r21") (feature ~id:"a43" ~geometry cafe)

let test_tags () =
  check "tags"
    (Some
       (["n42"; "A \\\\ B"; "museum"]
       @ position
       @ [ "2 rue de Cluny, 75005 Paris"
         ; "Mo 10:00-12:00"
         ; "https://ocsigen.org"
         ; "yes"
         ; "0.301"
         ]
       )
    )
    (feature
       {|{"name": "A\t\\ B", "tourism": "museum", "wikidata": "Q1",
          "name:en": "A", "addr:housenumber": "2",
          "addr:street": "Rue de Cluny", "addr:postcode": "75005",
          "addr:city": "Paris", "opening_hours": "Mo 10:00-12:00",
          "contact:website": "https://ocsigen.org", "wheelchair": "yes"}|}
    )

let () =
  let case name test = Alcotest.test_case name `Quick test in
  Alcotest.run "import"
    [ ( "OpenStreetMap"
      , [ case "places" test_places
        ; case "areas" test_areas
        ; case "tags" test_tags
        ] )
    ]
