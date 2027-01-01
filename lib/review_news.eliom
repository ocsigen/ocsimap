open%shared Ocsimap_domain

module%server Notif = Os.Notif.Make_Simple (struct
  type key = Osm_id.t
  type notification = Review.news
end)

let%server listened : Osm_id.t option Eliom.Reference.Volatile.eref =
  Eliom.Reference.Volatile.eref ~scope:Eliom.Common.default_process_scope None

let%server listen place =
  Option.iter Notif.unlisten (Eliom.Reference.Volatile.get listened);
  Eliom.Reference.Volatile.set listened (Some place);
  Notif.listen place

let%server tell place news = Notif.notify ~notfor:`Me place news
let%client news, receive = React.E.create ()

let%server () =
  Os.Session.on_start_process (fun _ ->
      let news : (Osm_id.t * Review.news) Eliom.Eliom_react.Down.t =
        Notif.client_ev ()
      in
      ignore
        [%client
          ( Eliom.Lib.Dom_reference.retain Js_of_ocaml.Dom_html.window
              ~keep:(React.E.map receive ~%news)
            : unit
          )];
      Lwt.return_unit
  )

(* The stream keeps what comes between this call and the display of the page. *)
let%client follow place show =
  let about_place (other, news) =
    if Osm_id.compare place other = 0 then Some news else None
  in
  let news = Lwt_react.E.to_stream (React.E.fmap about_place news) in
  Eliom.Client.Page_status.while_active (fun () -> Lwt_stream.iter show news)
