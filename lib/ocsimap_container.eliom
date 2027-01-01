open%shared Eliom.Content.Html.F
open%client Js_of_ocaml

let%rpc get_wrong_pdata () :
    ((string * string) * (string * string)) option Lwt.t =
  Lwt.return @@ Eliom.Reference.Volatile.get Os.Msg.wrong_pdata

let%shared to_main_page () = Link.to_ Os.Services.main_service ()

(* Shown until the user has given a name and a password. *)
let%shared welcome_panel () =
  let%lwt wrong_pdata = get_wrong_pdata () in
  let information, ((firstname, lastname), (password1, password2)) =
    match wrong_pdata with
    | None -> [%i18n take_time_enter_name_password], (("", ""), ("", ""))
    | Some data -> [%i18n wrong_data_fix], data
  in
  let title = [%i18n S.welcome ~capitalize:true] in
  Lwt.return
    (Panel.make High ~title
       ~cap:(Cap.titled Brand ~back:(to_main_page ()) [h1 [txt title]])
       [ div
           ~a:[a_class ["ocsimap-text"]]
           [ p information
           ; Os.User_view.information_form
               ~a_placeholder_password:[%i18n S.password ~capitalize:true]
               ~a_placeholder_retype_password:
                 [%i18n S.retype_password ~capitalize:true]
               ~a_placeholder_firstname:[%i18n S.your_first_name]
               ~a_placeholder_lastname:[%i18n S.your_last_name]
               ~text_submit:[%i18n S.submit ~capitalize:true] ~firstname
               ~lastname ~password1 ~password2 ()
           ; p [Account_deletion.button ()]
           ]
       ]
    )

let%shared attribution () =
  let openstreetmap =
    a ~service:Ocsimap_services.openstreetmap_service [txt "OpenStreetMap"] ()
  in
  p
    ~a:[a_class ["ocsimap-attribution"]]
    [%i18n map_contributors ~openstreetmap:[openstreetmap]]

let%shared get_user = function
  | None -> Lwt.return_none
  | Some myid ->
      let%lwt user = Os.User_proxy.get_data myid in
      Lwt.return_some user

let%client open_touched = function
  | Map_engine.Tap (Place {id; _}) ->
      Link.follow (Link.to_ Place_services.place_service id)
  | Long_press position ->
      Link.follow (Link.to_ Place_services.point_service position)
  | Tap (Alternative _ | Ground _) -> Lwt.return_unit

(* Only the database knows which names of the map have a page. *)
let%client place_or_point = function
  | Map_engine.Tap (Place {id; name; at}) as touch ->
      let%lwt exists = Place_page.exists id in
      if exists
      then Lwt.return touch
      else (
        Map_name.remember at name;
        Lwt.return (Map_engine.Long_press at)
      )
  | (Tap (Alternative _ | Ground _) | Long_press _) as touch -> Lwt.return touch

let%client call_touch on_touch touch =
  Error_report.catch (fun () ->
      match%lwt Last_request.answer (fun () -> place_or_point touch) with
      | Some touch -> on_touch touch
      | None -> Lwt.return_unit
  )

let%shared page
    ?(markers = [])
    ?(subject = [])
    ?(privacy = Ocsimap_map.Public)
    ?touch
    myid_o
    panel =
  let%lwt me, preferences =
    Lwt.both (get_user myid_o) (User_preferences.get ())
  in
  let%lwt panel =
    match me with
    | Some me when not (Os.User.is_complete me) -> welcome_panel ()
    | Some _ | None -> Lwt.return panel
  in
  let title =
    String.concat " · " [Panel.title panel; Ocsimap_base.displayed_app_name]
  in
  ignore
    [%client
      ( Eliom.Client.onload (fun () ->
            (* The head of the document is the same for all the pages. *)
            Dom_html.document##.title := Js.string ~%title;
            Ocsimap_map.display ~%privacy ~subject:~%subject
              ~markers:(List.map Marker.view ~%markers)
              (call_touch (Option.value ~%touch ~default:open_touched))
        )
        : unit
      )];
  let language = Ocsimap_i18n.(string_of_language (get_language ())) in
  Lwt.return
    (Os.Page.content
       ~html_a:[a_lang language; User_preferences.theme_attribute preferences]
       ~a:[a_class ["ocsimap-page"]]
       ~title
       [ Ocsimap_map.view ()
       ; attribution ()
       ; Map_controls.make ()
       ; Panel.view panel
       ]
    )

let%shared text_page myid_o ~title contents =
  let cap = Cap.titled Brand ~back:(to_main_page ()) [h1 [txt title]] in
  page myid_o
    (Panel.make Medium ~title ~cap [div ~a:[a_class ["ocsimap-text"]] contents])
