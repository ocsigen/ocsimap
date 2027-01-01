let () =
  Alcotest.run "domain"
    [ Test_camera.suite
    ; Test_osm_id.suite
    ; Test_clock.suite
    ; Test_weekday.suite
    ; Test_opening.suite
    ; Test_person.suite
    ; Test_picture_format.suite
    ; Test_point.suite
    ; Test_saved_list.suite
    ; Test_suggestion.suite
    ; Test_website.suite
    ; Test_distance.suite
    ; Test_location.suite
    ; Test_lonlat.suite
    ; Test_duration.suite
    ; Test_elapsed.suite
    ; Test_endpoint.suite
    ; Test_route_profile.suite
    ; Test_review.suite
    ; Test_route.suite
    ; Test_preferences.suite
    ; Test_proposal.suite
    ; Test_viewpoint.suite
    ; Test_selection.suite
    ; Test_itinerary.suite
    ]
