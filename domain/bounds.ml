type t = {south_west : Lonlat.t; north_east : Lonlat.t} [@@deriving json]

let equal a b =
  Lonlat.equal a.south_west b.south_west
  && Lonlat.equal a.north_east b.north_east

let centre {south_west; north_east} =
  { Lonlat.lon = (south_west.lon +. north_east.lon) /. 2.
  ; lat = (south_west.lat +. north_east.lat) /. 2.
  }

let around centre distance =
  let opposite = Distance.of_metres (-.Distance.to_metres distance) in
  { south_west = Lonlat.move ~east:opposite ~north:opposite centre
  ; north_east = Lonlat.move ~east:distance ~north:distance centre
  }
