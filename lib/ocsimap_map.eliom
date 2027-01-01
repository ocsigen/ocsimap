open%shared Ocsimap_domain

let%shared expected_bounds () =
  Camera.bounds (Option.value (Map_address.camera ()) ~default:Region.camera)

let%client bounds, set_bounds = React.S.create None
let%server visible = expected_bounds

let%client visible () =
  match React.S.value bounds with
  | Some bounds -> bounds
  | None -> expected_bounds ()

type%shared privacy = Public | Private

type%client page =
  {privacy : privacy; is_restored : bool; touch : Map_engine.touch -> unit Lwt.t}

(* The page displayed. The first one starts the map. *)
let%client page = ref None

let%client on_view camera bounds =
  set_bounds (Some bounds);
  match !page with
  | Some {privacy = Public; _} -> Map_address.write camera
  | Some {privacy = Private; _} | None -> ()

(* During a film *)
let%client film_touch = ref None

let%client on_touch touch =
  match !film_touch, !page with
  | Some film_touch, _ -> film_touch ()
  | None, Some page -> Lwt.async (fun () -> page.touch touch)
  | None, None -> ()

let%client during_film ~on_touch film =
  film_touch := Some on_touch;
  Lwt.finalize film (fun () ->
      film_touch := None;
      Lwt.return_unit
  )

(* The zoom level at which the subject of a page appears. *)
let%client close_zoom = 16.

let%client first_camera = function
  | [centre] -> {Camera.centre; zoom = close_zoom}
  | [] | _ :: _ :: _ -> Region.camera

let%client show_subject positions =
  match !page, positions with
  | None, _ | Some {is_restored = true; _}, _ -> ()
  | Some _, [] -> Map_engine.with_view on_view
  | Some _, [centre] -> Map_engine.approach ~zoom:close_zoom centre
  | Some _, _ :: _ :: _ -> Map_engine.fit positions

let%client show_device location =
  page := Option.map (fun page -> {page with privacy = Private}) !page;
  if Location.is_rough location
  then (
    let {Bounds.south_west; north_east} = Location.bounds location in
    Map_engine.set_device None;
    Map_engine.fit [south_west; north_east]
  )
  else (
    Map_engine.set_device (Some (Marker.view (Marker.device location.position)));
    Map_engine.fly_to ~zoom:close_zoom location.position
  )

let%server container =
  Eliom.Content.Html.(
    Id.create_global_elt (D.div ~a:[D.a_class ["ocsimap-map"]] [])
  )

let%client container = ~%container

let%client display ?(markers = []) ?(subject = []) privacy touch =
  let camera = Map_address.camera () in
  let previous = !page in
  let privacy =
    match previous, privacy, subject, camera with
    | Some {privacy; _}, Public, [], None ->
        (* The map still shows what it did in the previous page. *)
        privacy
    | _ -> privacy
  in
  page := Some {privacy; is_restored = Option.is_some camera; touch};
  ( match previous, camera with
  | None, _ ->
      Map_engine.start container ~on_view ~on_touch
        (Option.value camera ~default:(first_camera subject))
  | Some _, Some {centre; zoom} -> Map_engine.fly_to ~zoom centre
  | Some _, None -> Map_engine.level ()
  );
  Map_engine.show_routes None;
  Map_engine.set_markers markers;
  show_subject subject

let%shared view () =
  Eliom.Content.Html.F.(
    div ~a:[a_role ["region"]; a_aria "label" [[%i18n S.map]]] [container]
  )
