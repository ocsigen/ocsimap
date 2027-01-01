open%client Ocsimap_domain
open%shared Eliom.Content.Html.F
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

type%shared emphasis = Primary | Secondary

let%shared classes emphasis =
  [ "ocsimap-button"
  ; ( match emphasis with
    | Primary -> "ocsimap-button-primary"
    | Secondary -> "ocsimap-button-secondary"
    )
  ]

let%shared contents icon text =
  Option.to_list (Option.map Icon.view icon) @ [span [text]]

let%shared named name = [a_class ["ocsimap-icon-button"]; a_aria "label" [name]]

let%shared link ?(emphasis = Secondary) ?icon text destination =
  Link.make
    ~a:[a_class (classes emphasis)]
    (contents icon (txt text))
    destination

let%shared download ?icon ~file ~service text =
  a ~xhr:false ~service
    ~a:[a_class (classes Secondary); a_download (Some file)]
    (contents icon (txt text))
    ()

let%shared icon_link icon name destination =
  Link.make ~a:(named name) [Icon.view icon] destination

let%shared icon_button ?(a = []) icon name =
  button ~a:((a_button_type `Button :: named name) @ a) [Icon.view icon]

let%shared button_with
    ?(a = []) ?(emphasis = Secondary) ?(kind = `Button) ?icon text =
  button
    ~a:(a_class (classes emphasis) :: a_button_type kind :: a)
    (contents icon text)

let%shared button ?a ?emphasis ?kind ?icon text =
  button_with ?a ?emphasis ?kind ?icon (txt text)

let%client chosen_files input =
  let list files =
    List.filter_map
      (fun i -> Js.Opt.to_option (files##item i))
      (List.init files##.length Fun.id)
  in
  Js.Opt.case input##.files (fun () -> []) list

let%client follow_choices field choose =
  Lwt_js_events.(
    async (fun () ->
        changes field (fun _ _ ->
            choose (chosen_files field);
            (* So that the same file can be chosen again *)
            field##.value := Js.string "";
            Lwt.return_unit
        )
    )
  )

let%client file_chooser ?a ?icon ~a_input text choose =
  let input =
    Eliom.Content.Html.D.Raw.input
      ~a:
        (a_class ["ocsimap-hidden"] :: a_input_type `File
        :: a_accept (List.map Picture_format.media_type Picture_format.all)
        :: a_input
        )
      ()
  in
  follow_choices (Eliom.Content.Html.To_dom.of_input input) choose;
  label ?a
    [input; span ~a:[a_class (classes Secondary)] (contents icon (txt text))]

let%client photos_chooser ?a ?icon text choose =
  file_chooser ?a ?icon ~a_input:[a_multiple ()] text choose

let%client photo_chooser ?icon text choose =
  file_chooser ?icon ~a_input:[] text (List.iter choose)

let%shared row controls = div ~a:[a_class ["ocsimap-actions"]] controls
