open%client Eliom.Content.Html
open%client Js_of_ocaml

type%client state = Ready | Awaited | Refused of string

let%client show ?onclose ~title ~button contents submit =
  let state, set_state = React.S.create Ready in
  let refusal =
    React.S.map (function Refused why -> why | Ready | Awaited -> "") state
  in
  let is_awaited = React.S.map (( = ) Awaited) state in
  let submit close () =
    set_state Awaited;
    match%lwt submit () with
    | Ok next ->
        let%lwt () = close () in
        next ()
    | Error why -> set_state (Refused why); Lwt.return_unit
    | exception exn -> set_state Ready; Lwt.reraise exn
  in
  let form close =
    F.Raw.form
      ~a:
        [ F.a_onsubmit (fun event ->
              Dom.preventDefault event;
              Error_report.async (submit close)
          )
        ]
      (contents close
      @ [ F.p
            ~a:[F.a_class ["ocsimap-refusal"]; F.a_role ["alert"]]
            [R.txt refusal]
        ; Control.button ~kind:`Submit ~emphasis:Primary button
            ~a:
              [ R.filter_attrib (F.a_disabled ()) is_awaited
              ; Waiting.attribute is_awaited
              ]
        ]
      )
  in
  Popup.show ?onclose ~title (fun close -> [form close])
