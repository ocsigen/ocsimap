open%shared Eliom.Content.Html.F

let%client locate () =
  match%lwt Device_position.get () with
  | Some position ->
      Ocsimap_map.show_device position;
      Lwt.return_unit
  | None ->
      Os.Msg.msg ~level:`Err [%i18n S.position_unavailable];
      Lwt.return_unit

let%shared zoom_button icon name levels =
  Control.icon_button icon name
    ~a:[a_onclick [%client fun _ -> Map_engine.zoom_by ~%levels]]

let%shared make () =
  div
    ~a:[a_class ["ocsimap-controls"]]
    [ div
        ~a:[a_class ["ocsimap-controls-zoom"]]
        [ zoom_button Plus [%i18n S.zoom_in] 1.
        ; zoom_button Minus [%i18n S.zoom_out] (-1.)
        ]
    ; div
        [ Control.icon_button Locate [%i18n S.my_position]
            ~a:[a_onclick [%client fun _ -> Lwt.async locate]]
        ]
    ]
