open%client Ocsimap_domain
open%client Eliom.Content.Html
open%client Js_of_ocaml

let%client view_symbol symbol =
  [Icon.view (Icon.of_symbol symbol); Hidden.text (Notation.symbol symbol)]

let%client view_tint tint =
  [ F.span
      ~a:[F.a_class ["ocsimap-swatch"; Colour.css_class (User tint)]]
      [Hidden.text (Notation.tint tint)]
  ]

let%client name_field name =
  let label = [%i18n S.list_name] in
  D.input
    ~a:
      [ D.a_input_type `Text
      ; D.a_required ()
      ; D.a_maxlength Saved_list.longest_name
      ; D.a_placeholder label
      ; D.a_aria "label" [label]
      ; D.a_value name
      ]
    ()

(* [save] returns what to do next, or nothing if the name is refused. *)
let%client ask ~title {Saved_list.name; symbol; tint} save =
  let symbols, chosen_symbol =
    Choice.field Tabs ~initial:symbol Saved_list.symbols ~view:view_symbol
      ~name:"symbol" ~legend:[%i18n S.list_symbol]
  in
  let tints, chosen_tint =
    Choice.field Tabs ~initial:tint Tint.all ~view:view_tint ~name:"tint"
      ~legend:[%i18n S.list_colour]
  in
  let name = name_field name in
  let%lwt () =
    Popup_form.show ~title ~button:[%i18n S.save]
      (fun _ -> [(name :> Html_types.form_content elt); symbols; tints])
      (fun () ->
        let%lwt saved =
          save
            { Saved_list.name = Js.to_string (To_dom.of_input name)##.value
            ; symbol = Option.value ~default:symbol (React.S.value chosen_symbol)
            ; tint = Option.value ~default:tint (React.S.value chosen_tint)
            }
        in
        Lwt.return (Option.to_result saved ~none:[%i18n S.list_name_refused])
      )
  in
  (To_dom.of_input name)##focus;
  Lwt.return_unit

let%client new_look = {Saved_list.name = ""; symbol = Star; tint = Blue}

let%client create on_created =
  ask ~title:[%i18n S.new_list] new_look (fun look ->
      let%lwt created = Saved_lists.create look in
      Lwt.return (Option.map (fun id () -> on_created id) created)
  )

let%client change {Saved_list.id; look; _} on_changed =
  ask ~title:[%i18n S.change_list] look (fun look ->
      let%lwt is_changed = Saved_lists.change id look in
      Lwt.return (if is_changed then Some on_changed else None)
  )
