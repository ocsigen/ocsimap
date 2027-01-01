open%shared Ocsimap_domain
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt
module%client Map_view = Cartography.Map_view

type%shared target =
  | Place of {id : Osm_id.t; name : string; at : Lonlat.t}
  | Alternative of int
  | Ground of Lonlat.t

type%shared touch = Tap of target | Long_press of Lonlat.t

let%client target = function
  | Map_view.Place {osm; name; at; _} ->
      Place {id = Map_value.osm_id osm; name; at = Map_value.lonlat at}
  | Alternative rank -> Alternative rank
  | Ground at -> Ground (Map_value.lonlat at)

let%client dark =
  Dom_html.window##matchMedia (Js.string "(prefers-color-scheme: dark)")

let%client chosen_theme = ref Preferences.System

let%client is_dark () =
  match !chosen_theme with
  | Light -> false
  | Dark -> true
  | System -> Js.to_bool dark##.matches

let%client theme () = if is_dark () then Map_view.Calm_dark else Calm

let%client route_colours () =
  let others =
    if is_dark ()
    then {Map_view.inside = 0x687086; edge = 0x3c4356}
    else {inside = 0xb0aaa0; edge = 0x80796e}
  in
  {Map_view.first = {inside = 0xf0641e; edge = 0x9e3808}; others}

let%client file path =
  Eliom.Content.Xml.uri_of_string
    (Eliom.Content.Html.F.make_uri ~absolute_path:true
       ~service:(Eliom.Service.static_dir ())
       path
    )

(* The one of the pages *)
let%client font =
  let files weight =
    List.map
      (fun characters ->
        file ["fonts"; Printf.sprintf "barlow-%d-%s.woff2" weight characters]
      )
      ["latin-ext"; "latin"]
  in
  {Map_view.regular = files 400; bold = files 700}

let%server url = !Ocsimap_config.map_url
let%client data = Option.value ~%url ~default:(file ["map"; Region.map])
let%client insets = ref {Map_view.top = 0.; right = 0.; bottom = 0.; left = 0.}
let%client read_view f view = f (Map_value.camera view) (Map_value.bounds view)
let%client moves, tell_moves = React.E.create ()

let%client create container {Camera.centre; zoom} ~on_view ~on_touch =
  let%lwt map =
    Promise.to_lwt
      (Map_view.create ~font ~icon_scale:1.15 ~insets:!insets ~data
         ~assets:(file ["map"; "engine"])
         ~theme:(theme ())
         ~centre:(Map_value.position centre)
         ~zoom
         (Eliom.Content.Html.To_dom.of_div container)
      )
  in
  (* The map outlives the page in which it starts. *)
  let call f x = Eliom.Client.outside_page (fun () -> f x) in
  let touch = call on_touch in
  Map_view.set_route_colours map (route_colours ());
  Map_view.on_view map (call (read_view on_view));
  Map_view.on_user_move map (call tell_moves);
  Map_view.on_tap map (fun place -> touch (Tap (target place)));
  Map_view.on_long_press map (fun position ->
      touch (Long_press (Map_value.lonlat position))
  );
  Lwt.return map

(* [None] if it cannot be shown *)
let%client map, map_created = Lwt.wait ()

let%client start container camera ~on_view ~on_touch =
  Lwt.async (fun () ->
      let%lwt created =
        try%lwt
          let%lwt map = create container camera ~on_view ~on_touch in
          Lwt.return_some map
        with e ->
          Error_report.log e;
          Os.Msg.msg ~level:`Err [%i18n S.map_unavailable];
          Lwt.return_none
      in
      Lwt.wakeup map_created created;
      Lwt.return_unit
  )

(* Until the map is ready, its promise alone would first call the last function
   that waits for it. *)
let%client queue = ref map

let%client with_map f =
  let call map =
    Lwt.async (fun () -> Option.iter f map; Lwt.return_unit);
    map
  in
  queue := Lwt.map call !queue

let%client apply_theme () =
  with_map (fun map ->
      Map_view.set_theme map (theme ());
      Map_view.set_route_colours map (route_colours ())
  )

let%client set_theme theme =
  chosen_theme := theme;
  apply_theme ()

let%client () =
  dark##.onchange := Dom.handler (fun _ -> apply_theme (); Js._true)

let%client with_view f = with_map (fun map -> read_view f (Map_view.view map))
let%client move f = tell_moves (); with_map f

let%client fly_to ?zoom centre =
  move (fun map -> Map_view.fly_to map ?zoom (Map_value.position centre))

let%client approach ~zoom centre =
  move (fun map ->
      let zoom = Float.max zoom (Map_view.view map).zoom in
      Map_view.fly_to map ~zoom (Map_value.position centre)
  )

let%client fit positions =
  move (fun map -> Map_view.fit map (List.map Map_value.position positions))

let%client zoom_by levels = move (fun map -> Map_view.zoom_by map levels)

let%client ask f =
  let%lwt map = Lwt.protected map in
  Lwt.return (Option.bind map f)

let%client viewpoint ~height =
  ask (fun map -> Some (Map_value.viewpoint (Map_view.viewpoint ~height map)))

let%client overview positions =
  ask (fun map ->
      Option.map Map_value.viewpoint
        (Map_view.overview map (List.map Map_value.position positions))
  )

let%client prepare_film () = with_map Map_view.prepare_to_tilt

let%client look viewpoint =
  with_map (fun map -> Map_view.look map (Map_value.map_viewpoint viewpoint))

let%client level () = with_map Map_view.level

type%client covered = {left : int; bottom : int}

let%client set_covered {left; bottom} =
  let covered =
    {Map_view.top = 0.; right = 0.; left = float left; bottom = float bottom}
  in
  insets := covered;
  with_map (fun map -> Map_view.set_insets map covered)

let%client markers = ref []
let%client device = ref None

let%client show_markers () =
  let marker (at, element) =
    ( Map_value.position at
    , (Eliom.Content.Html.To_dom.of_div element :> Dom_html.element Js.t) )
  in
  let all = List.map marker (Option.to_list !device @ !markers) in
  with_map (fun map -> Map_view.set_markers map all)

let%client set_markers elements =
  markers := elements;
  show_markers ()

let%client set_device element =
  device := element;
  show_markers ()

let%client add_markers elements = set_markers (!markers @ elements)

let%client find_routes profile ~origin ~destination =
  match%lwt Lwt.protected map with
  | None -> Lwt.return (Itinerary.Failed No_data)
  | Some map ->
      let%lwt found =
        Promise.to_lwt
          (Map_view.itinerary map
             (Map_value.profile profile)
             ~origin:(Map_value.position origin)
             ~destination:(Map_value.position destination)
          )
      in
      Lwt.return (Map_value.answer found)

let%client show_routes proposals =
  with_map (fun map ->
      Map_view.show_routes map
        (List.map (fun {Proposal.route; _} -> Map_value.path route) proposals)
  )
