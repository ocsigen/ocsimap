open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared make ?trailing ({Place.id; name; address; _} as place) =
  Row.link ?trailing
    (Marker.drawing (Marker.place place))
    ~title:[txt name]
    ~detail:(List.map txt (Option.to_list address))
    (Link.to_ Place_services.place_service id)

let%shared point ({Point.position; _} as point) =
  Row.link
    (Marker.drawing (Marker.point point))
    ~title:[txt (Point.title point)]
    ~detail:(List.map txt (Option.to_list (Point.detail point)))
    (Link.to_ Place_services.point_service position)
