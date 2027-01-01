open%shared Ocsimap_domain
open%shared Eliom.Content.Html

let%rpc change myid (point : Point.t) : bool Lwt.t =
  match Point.check point with
  | None -> Lwt.return_false
  | Some point ->
      let%lwt () = Point_db.change_name myid point in
      Lwt.return_true

let%client show_again position () =
  Eliom.Client.change_page ~replace:true ~service:Place_services.point_service
    position ()

let%client ask ({Point.position; _} as point) () =
  let field =
    Text_field.make
      (Option.value (Point.known_name point) ~default:"")
      ~a:[F.a_maxlength Point.longest_name]
      ~label:[%i18n S.point_name]
  in
  let%lwt () =
    Popup_form.show ~title:[%i18n S.name_point] ~button:[%i18n S.save]
      (fun _ -> [field])
      (fun () ->
        let%lwt is_changed =
          change {point with name = Some (Text_field.text field)}
        in
        Lwt.return
          ( if is_changed
            then Ok (show_again position)
            else Error [%i18n S.point_name_refused]
          )
      )
  in
  Text_field.focus field; Lwt.return_unit

let%shared button ({Point.name; _} as point) ~is_saved =
  let is_hidden =
    match name with
    | Some _ -> Eliom.Shared.React.S.const false
    | None -> Eliom.Shared.React.S.map [%shared not] is_saved
  in
  Control.button ~icon:Pencil [%i18n S.name]
    ~a:
      [ F.a_onclick [%client fun _ -> Error_report.async (ask ~%point)]
      ; R.filter_attrib (F.a_hidden `Hidden) is_hidden
      ]
