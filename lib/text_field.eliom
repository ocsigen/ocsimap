open%client Eliom.Content.Html
open%client Js_of_ocaml

let%client make ?(a = []) ?(kind = `Text) ~label text =
  D.input
    ~a:
      (D.a_input_type kind :: D.a_placeholder label :: D.a_aria "label" [label]
     :: D.a_value text :: a
      )
    ()

let%client text field = Js.to_string (To_dom.of_input field)##.value
let%client focus field = (To_dom.of_input field)##focus
