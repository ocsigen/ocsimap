open%client Ocsimap_domain
module%client Map_view = Cartography.Map_view

let%client position {Lonlat.lon; lat} = {Map_view.lon; lat}
let%client lonlat {Map_view.lon; lat} = {Lonlat.lon; lat}

let%client camera {Map_view.centre; zoom; _} =
  {Camera.centre = lonlat centre; zoom}

let%client bounds {Map_view.south_west; north_east; _} =
  {Bounds.south_west = lonlat south_west; north_east = lonlat north_east}

let%client viewpoint {Map_view.at; height; zoom; bearing; pitch} =
  {Viewpoint.at = lonlat at; height; zoom; bearing; pitch}

let%client map_viewpoint {Viewpoint.at; height; zoom; bearing; pitch} =
  {Map_view.at = position at; height; zoom; bearing; pitch}

let%client osm_id {Map_view.element; id} =
  let element =
    match element with
    | Map_view.Node -> Osm_id.Node
    | Way -> Way
    | Relation -> Relation
  in
  {Osm_id.element; id}

let%client profile : Route_profile.t -> Map_view.profile = function
  | Walking -> Foot
  | Cycling Fast -> Bicycle Fast
  | Cycling Balanced -> Bicycle Balanced
  | Cycling Quiet -> Bicycle Quiet
  | Driving -> Car

let%client route {Map_view.duration; length; path; _} =
  { Route.duration = Duration.of_seconds duration
  ; length = Distance.of_metres length
  ; path = List.map lonlat (Array.to_list path)
  }

let%client answer = function
  | Ok {Map_view.route = recommended; alternatives; _} ->
      Itinerary.Proposed
        (Proposal.propose ~recommended:(route recommended)
           (List.map route alternatives)
        )
  | Error Map_view.No_route -> Failed No_route
  | Error Outside_map -> Failed Outside_map
  | Error Data_unavailable -> Failed No_data

let%client path {Route.path; _} = Array.of_list (List.map position path)
