open%client Ocsimap_domain
open%client Eliom.Content.Html
open%client Js_of_ocaml

(* Radio buttons, and the value that they choose *)
let%client choice ~legend ~name ~view initial values =
  let chosen, choose = React.S.create initial in
  let button value =
    { Choice.checked = React.S.map (fun chosen -> chosen = value) chosen
    ; choose = (fun () -> choose value)
    ; contents = view value
    }
  in
  Choice.make Tabs ~legend ~name (List.map button values), chosen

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

let%client form
    (name : Html_types.input elt) {Saved_list.symbol; tint; _} ~refusal submit =
  let symbols, symbol =
    choice symbol Saved_list.symbols ~view:view_symbol ~name:"symbol"
      ~legend:[%i18n S.list_symbol]
  in
  let tints, tint =
    choice tint Tint.all ~view:view_tint ~name:"tint"
      ~legend:[%i18n S.list_colour]
  in
  let look () =
    { Saved_list.name = Js.to_string (To_dom.of_input name)##.value
    ; symbol = React.S.value symbol
    ; tint = React.S.value tint
    }
  in
  F.Raw.form
    ~a:
      [ F.a_onsubmit (fun event ->
            Dom.preventDefault event;
            Error_report.async (fun () -> submit (look ()))
        )
      ]
    [ (name :> Html_types.form_content elt)
    ; F.p ~a:[F.a_class ["ocsimap-refusal"]; F.a_role ["alert"]] [R.txt refusal]
    ; symbols
    ; tints
    ; Control.button ~kind:`Submit ~emphasis:Primary [%i18n S.save]
    ]

(* [save] returns what to do next, or nothing if the name is refused. *)
let%client ask ~title ({Saved_list.name; _} as look) save =
  let name = name_field name in
  let refusal, set_refusal = React.S.create "" in
  let submit close look =
    match%lwt save look with
    | Some next ->
        let%lwt () = close () in
        next ()
    | None ->
        set_refusal [%i18n S.list_name_refused];
        Lwt.return_unit
  in
  let%lwt () =
    Popup.show ~title (fun close -> [form name look ~refusal (submit close)])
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
