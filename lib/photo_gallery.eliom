open%client Ocsimap_domain
open%shared Eliom.Content.Html
open%client Js_of_ocaml

let%client slide ({Photo.author; _} as photo) =
  F.figure
    ~figcaption:(`Bottom (F.figcaption [F.txt (Person.full_name author)]))
    [Photo_view.make photo]

let%client carousel photos position =
  let update, move = React.E.create () in
  let change direction = move direction in
  let length = List.length photos in
  let {Ot.Carousel.elt; pos; vis_elts; _} =
    Ot.Carousel.make ~position ~update (List.map slide photos)
  in
  let named name = [F.a_aria "label" [name]] in
  let contents =
    F.div
      ~a:[F.a_class ["ocsimap-carousel"]]
      [ elt
      ; Ot.Carousel.previous ~a:(named [%i18n S.previous_photo]) ~change ~pos []
      ; Ot.Carousel.next
          ~a:(named [%i18n S.next_photo])
          ~change ~pos ~vis_elts ~length []
      ]
  in
  contents, change

let%client show photos position () =
  let contents, change = carousel photos position in
  let keys = Ot.Carousel.bind_arrow_keys ~change Dom_html.document##.body in
  Eliom.Client.onunload (fun () -> Lwt.cancel keys);
  Popup.show ~title:[%i18n S.photos]
    ~onclose:(fun () -> Lwt.cancel keys; Lwt.return_unit)
    (fun _ -> [contents])

let%shared shown = 2

let%shared tiles photos =
  let show =
    [%client
      (fun position -> Error_report.async (show ~%photos position) : int -> unit)]
  in
  let others = List.length photos - shown in
  let count position =
    if position = shown - 1 && others > 0
    then [F.span [F.txt (Printf.sprintf "+%d" others)]]
    else []
  in
  let photo position photo =
    F.button
      ~a:
        [ F.a_button_type `Button
        ; F.a_onclick [%client fun _ -> ~%show ~%position]
        ]
      (Photo_view.make photo :: count position)
  in
  F.div
    ~a:[F.a_class ["ocsimap-photos"]]
    (List.mapi photo (List.take shown photos))

let%shared view = function [] -> F.div [] | photos -> tiles photos

let%shared make photos =
  F.div
    [ R.node
        (Eliom.Shared.React.S.map ~eq:[%shared ( == )] [%shared view] photos)
    ]
