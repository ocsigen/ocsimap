open%shared Ocsimap_domain
open%shared Eliom.Content.Html

let%shared count places =
  let n = List.length places in
  [%i18n S.places_count ~n ~many:(Notation.is_many n)]

let%shared list_row {Saved_list.id; look = {name; symbol; tint}; places} =
  let names = List.map (fun {Place.name; _} -> name) places in
  Row.link
    (Milestone.view (User tint) (Icon.of_symbol symbol))
    ~title:[F.txt name]
    ~detail:[F.txt (String.concat " · " (count places :: names))]
    (Link.to_ Saved_services.list_service id)

let%client open_list id =
  Eliom.Client.change_page ~service:Saved_services.list_service id ()

let%shared new_list () =
  Control.button ~icon:Plus [%i18n S.new_list]
    ~a:
      [ F.a_onclick
          [%client
            fun _ -> Error_report.async (fun () -> List_form.create open_list)]
      ]

let%shared address_row addresses kind =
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

let%shared saved_page () =
  let%lwt addresses, lists =
    Lwt.both (Stops.my_addresses ()) (Saved_lists.get ())
  in
  let title = [%i18n S.my_places] in
  let cap =
    Cap.titled Brand
      ~back:(Link.to_ Os.Services.main_service ())
      [F.h1 [F.txt title]]
  in
  let places =
    List.map
      (fun (look, place) -> Marker.saved_place look place)
      (Saved_list.marked lists)
  in
  Lwt.return
    ( List.map Marker.user_address addresses @ places
    , Panel.make Medium ~title ~cap
        [ Row.titled_list [%i18n S.my_addresses]
            (List.map (address_row addresses) User_address.kinds)
        ; Row.titled_list [%i18n S.my_lists] (List.map list_row lists)
        ; Control.row [new_list ()]
        ]
    )

let%client delete {Saved_list.id; look = {name; _}; _} () =
  let%lwt agreed =
    Ot.Popup.confirm
      [F.p [F.txt [%i18n S.delete_list_question ~name]]]
      [F.txt [%i18n S.delete]]
      [F.txt [%i18n S.cancel]]
  in
  if agreed
  then
    let%lwt () = Saved_lists.delete id in
    Eliom.Client.change_page ~replace:true ~service:Saved_services.saved_service
      () ()
  else Lwt.return_unit

let%client change ({Saved_list.id; _} as list) () =
  List_form.change list (fun () ->
      Eliom.Client.change_page ~replace:true
        ~service:Saved_services.list_service id ()
  )

let%shared list_page ({Saved_list.look = {name; tint; _}; places; _} as list) =
  let cap =
    Cap.titled (User tint)
      ~back:(Link.to_ Saved_services.saved_service ())
      [F.h1 [F.txt name]; F.p [F.txt (count places)]]
  in
  let rows, markers =
    List.split
      (List.map
         (fun place ->
           let row = Place_row.make place in
           row, Marker.place ~row place
         )
         places
      )
  in
  let contents =
    match rows with
    | [] -> Row.note [%i18n S.empty_list]
    | _ :: _ -> Row.list rows
  in
  let actions =
    Control.row
      [ Control.button ~icon:Pencil [%i18n S.change]
          ~a:[F.a_onclick [%client fun _ -> Error_report.async (change ~%list)]]
      ; Control.button ~icon:Trash [%i18n S.delete]
          ~a:[F.a_onclick [%client fun _ -> Error_report.async (delete ~%list)]]
      ]
  in
  markers, Panel.make Medium ~title:name ~cap [contents; actions]
