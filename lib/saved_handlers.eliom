open%shared Ocsimap_domain

let%shared sign_in myid_o _ _ = function
  | Os.Session.Not_connected ->
      let%lwt contents =
        Sign_in.contents [%i18n S.log_in_to_see_page ~capitalize:true]
      in
      Ocsimap_container.text_page myid_o ~title:[%i18n S.my_places] contents
  | e -> Ocsimap_page.Page_config.default_connected_error_page myid_o () () e

let%shared positions markers =
  List.map (fun {Marker.position; _} -> position) markers

let%shared saved_handler myid () () =
  let%lwt markers, panel = Saved_page.saved_page () in
  Ocsimap_container.page (Some myid) ~privacy:Private ~markers
    ~subject:(positions markers) panel

let%shared list_handler myid id () =
  let%lwt lists = Saved_lists.get () in
  match List.find_opt (fun list -> Int64.equal list.Saved_list.id id) lists with
  | None -> Lwt.fail Eliom.Common.Eliom_404
  | Some list ->
      let markers, panel = Saved_page.list_page list in
      Ocsimap_container.page (Some myid) ~markers ~subject:(positions markers)
        panel

let%shared address_handler myid kind () =
  let%lwt addresses = Stops.my_addresses () in
  let address = User_address.find kind addresses in
  let panel, touch = Address_page.make kind address in
  let markers = List.map Marker.user_address (Option.to_list address) in
  Ocsimap_container.page (Some myid) ~privacy:Private ~touch ~markers
    ~subject:(positions markers) panel
