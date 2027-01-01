open%shared Eliom.Content.Html

type%shared style = Tabs | Pills | Cards | Stars

type%shared t =
  { checked : bool Eliom.Shared.React.S.t
  ; choose : (unit -> unit) Eliom.Client_value.t
  ; contents : Html_types.span_content_fun elt list
  }

let%shared css_class = function
  | Tabs -> "ocsimap-choice-tabs"
  | Pills -> "ocsimap-choice-pills"
  | Cards -> "ocsimap-choice-cards"
  | Stars -> "ocsimap-choice-stars"

let%shared button name {checked; choose; contents} =
  F.label
    [ F.Raw.input
        ~a:
          [ F.a_input_type `Radio
          ; F.a_name name
          ; R.filter_attrib (F.a_checked ()) checked
          ; F.a_onchange [%client fun _ -> ~%choose ()]
          ]
        ()
    ; F.span contents
    ]

let%shared make style ~legend ~name choices =
  F.fieldset
    ~legend:(F.legend ~a:[F.a_class ["ocsimap-hidden"]] [F.txt legend])
    ~a:[F.a_class ["ocsimap-choice"; css_class style]]
    (List.map (button name) choices)

let%client field style ~legend ~name ~view ?initial values =
  let chosen, choose = React.S.create initial in
  let choice value =
    { checked = React.S.map (( = ) (Some value)) chosen
    ; choose = (fun () -> choose (Some value))
    ; contents = view value
    }
  in
  make style ~legend ~name (List.map choice values), chosen
