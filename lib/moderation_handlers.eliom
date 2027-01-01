let%shared moderation_handler myid () () =
  let%lwt reports = Reports.get () in
  Ocsimap_container.text_page (Some myid) ~title:[%i18n S.reported_reviews]
    (Moderation_page.contents reports)
