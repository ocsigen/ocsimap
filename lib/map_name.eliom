open%shared Ocsimap_domain

let%client names = Hashtbl.create 16

let%client remember position name =
  Hashtbl.replace names (Lonlat.rounded position) name

let%client find position = Hashtbl.find_opt names (Lonlat.rounded position)
let%server find _ = None

let%shared complete ({Point.position; _} as point) =
  {point with Point.map_name = find position}
