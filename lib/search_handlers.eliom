let%shared search_handler myid_o query () =
  let%lwt me = Ocsimap_container.get_user myid_o in
  let%lwt panel = Search_page.search_page me query in
  Ocsimap_container.page myid_o panel
