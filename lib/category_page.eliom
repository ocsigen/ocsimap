open%shared Ocsimap_domain
open%shared Eliom.Content.Html
open%client Js_of_ocaml

let%rpc count_places (category : Category.t) (bounds : Bounds.t) : int Lwt.t =
  Place_db.count_in category bounds

let%rpc find_places (category : Category.t) (bounds : Bounds.t) (offset : int) :
    Place.t list Lwt.t =
  Place_db.find_in category bounds ~near:(Bounds.centre bounds)
    ~offset:(max 0 offset) ~limit:20

let%shared place_row ~near ({Place.id; name; address; position; _} as place) =
  Row.link
    (Marker.drawing (Marker.place place))
    ~trailing:
      (F.span [F.txt (Notation.distance (Lonlat.distance near position))])
    ~title:[F.txt name]
    ~detail:(List.map F.txt (Option.to_list address))
    (Link.to_ Place_services.place_service id)

(* The rows of places, and their markers. *)
let%shared rows_and_markers ~near places =
  List.split
    (List.map
       (fun place ->
         let row = place_row ~near place in
         row, Marker.place ~row place
       )
       places
    )

(* Another list, or another page, may have taken its place. *)
let%client is_displayed element =
  Js.to_bool (Dom_html.document##contains (To_dom.of_node element))

let%client load_failed _ ~retry =
  [ Row.note [%i18n S.load_failed]
  ; Control.button [%i18n S.retry] ~a:[F.a_onclick (fun _ -> retry ())]
  ]

(* The list of the places and their markers. It shows by itself the markers of
   the places that it adds. *)
let%shared place_list category bounds places =
  let near = Bounds.centre bounds in
  let rows, markers = rows_and_markers ~near places in
  let list = Row.list rows in
  let load =
    [%client
      ( let count = ref ~%(List.length places) in
        fun () ->
          let%lwt next = find_places ~%category ~%bounds !count in
          match next with
          | _ :: _ when is_displayed ~%list ->
              let rows, markers = rows_and_markers ~near:~%near next in
              count := !count + List.length next;
              Map_engine.add_markers (List.map Marker.view markers);
              Manip.appendChildren ~%list rows;
              Lwt.return_true
          | [] | _ :: _ -> Lwt.return_false
        : unit -> bool Lwt.t
      )]
  in
  Ot.Infinite_scroll.bind_raw ~container:list load
    ~fail:
      [%client
        ( load_failed
          : exn -> retry:(unit -> unit) -> Html_types.div_content elt list
        )];
  F.div [list], markers

let%shared count_text count =
  [F.txt [%i18n S.places_on_map ~n:count ~many:(Notation.is_many count)]]

let%shared find category bounds =
  Lwt.both (count_places category bounds) (find_places category bounds 0)

(* The browser shows the page at once: [follow] finds the first places. *)
let%server first_places category bounds =
  let%lwt found = find category bounds in
  Lwt.return_some found

let%client first_places _ _ = Lwt.return_none

let%client show_places category bounds ~count_line ~contents =
  let%lwt count, places = find category bounds in
  let list, markers = place_list category bounds places in
  Manip.replaceChildren count_line (count_text count);
  Manip.replaceChildren contents [list];
  Map_engine.set_markers (List.map Marker.view markers);
  Lwt.return_unit

let%client show_first_places category bounds ~count_line ~contents =
  try%lwt show_places category bounds ~count_line ~contents with
  | Lwt.Canceled as e -> Lwt.reraise e
  | e ->
      let%lwt failure = Error_report.view e in
      Manip.replaceChildren contents failure;
      Lwt.return_unit

(* The list follows the map: it changes when the map stops somewhere else. If
   the next one cannot be loaded, it stays. *)
let%client rec follow category ~count_line ~contents shown =
  let bounds = Ocsimap_map.visible () in
  let%lwt () =
    match shown with
    | Some shown when Bounds.equal bounds shown ->
        let%lwt _ = Lwt_react.E.next (React.S.changes Ocsimap_map.bounds) in
        Lwt.return_unit
    | Some _ ->
        Error_report.catch (fun () ->
            show_places category bounds ~count_line ~contents
        )
    | None -> show_first_places category bounds ~count_line ~contents
  in
  follow category ~count_line ~contents (Some bounds)

(* As [Ot.Spinner] draws it; [follow] replaces it. *)
let%shared spinner () =
  F.div ~a:[F.a_class ["ot-icon-spinner"; "ot-icon-animation-spinning"]] []

let%shared category_page category =
  let title = Notation.category ~many:true category in
  let bounds = Ocsimap_map.visible () in
  let%lwt found = first_places category bounds in
  let count, list, markers =
    match found with
    | None -> [], spinner (), []
    | Some (count, places) ->
        let list, markers = place_list category bounds places in
        count_text count, list, markers
  in
  let count_line = D.p count and contents = D.div [list] in
  let shown = Option.map (fun _ -> bounds) found in
  ignore
    [%client
      ( Eliom.Client.Page_status.while_active (fun () ->
            follow ~%category ~count_line:~%count_line ~contents:~%contents
              ~%shown
        )
        : unit
      )];
  let cap =
    Cap.titled (Family category)
      ~back:(Link.to_ Os.Services.main_service ())
      [F.h1 [F.txt title]; count_line]
  in
  Lwt.return (markers, Panel.make Medium ~title ~cap [contents])
