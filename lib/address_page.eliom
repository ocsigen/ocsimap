open%shared Ocsimap_domain
open%shared Eliom.Content.Html

let%shared link addresses kind =
  let detail =
    match User_address.find kind addresses with
    | Some {address; _} -> address
    | None -> [%i18n S.give_address]
  in
  Row.link
    (Milestone.view Brand (Icon.of_address_kind kind))
    ~title:[F.txt (Notation.address_kind kind)]
    ~detail:[F.txt detail]
    (Link.to_ Saved_services.address_service kind)

let%shared links addresses = List.map (link addresses) User_address.kinds

let%shared question = function
  | User_address.Home -> [%i18n S.where_do_you_live]
  | Work -> [%i18n S.where_do_you_work]

let%client show_addresses () =
  Eliom.Client.change_page ~service:Saved_services.saved_service () ()

let%client choose kind endpoint =
  Error_report.catch (fun () ->
      let%lwt () = Stops.set_my_address kind endpoint in
      show_addresses ()
  )

let%client delete kind () =
  let%lwt () = Stops.delete_my_address kind in
  show_addresses ()

let%shared current {User_address.kind; address; _} =
  [ Row.note address
  ; Control.row
      [ Control.button ~icon:Trash [%i18n S.delete]
          ~a:[F.a_onclick [%client fun _ -> Error_report.async (delete ~%kind)]]
      ]
  ]

let%shared make kind address =
  let title = question kind in
  let choose =
    [%client (fun stop -> choose ~%kind stop : Endpoint.t -> unit Lwt.t)]
  in
  let cap =
    Stop_finder.cap ~title
      ~back:(Link.to_ Saved_services.saved_service ())
      choose
  in
  ( Panel.make Medium ~title ~cap
      (Option.fold address ~none:[] ~some:current
      @ [Row.note [%i18n S.touch_the_map]]
      )
  , [%client (Stop_finder.touch ~%choose : Map_engine.touch -> unit Lwt.t)] )
