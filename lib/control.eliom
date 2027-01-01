open%shared Eliom.Content.Html.F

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

let%shared row controls = div ~a:[a_class ["ocsimap-actions"]] controls
