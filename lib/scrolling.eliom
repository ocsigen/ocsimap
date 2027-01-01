open%shared Eliom.Content.Html

let%client failure _ ~retry =
  [ Row.note [%i18n S.load_failed]
  ; Control.button [%i18n S.retry] ~a:[F.a_onclick (fun _ -> retry ())]
  ]

let%shared load_more ~container load =
  Ot.Infinite_scroll.bind_raw ~container load
    ~fail:
      [%client
        ( failure
          : exn -> retry:(unit -> unit) -> Html_types.div_content elt list
        )]
