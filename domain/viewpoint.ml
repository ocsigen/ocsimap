type t =
  {at : Lonlat.t; height : float; zoom : float; bearing : float; pitch : float}

let turn ~from direction =
  let degrees = Float.rem (direction -. from) 360. in
  if degrees > 180.
  then degrees -. 360.
  else if degrees < -180.
  then degrees +. 360.
  else degrees

let between a b progress =
  let mean from to_ = from +. (progress *. (to_ -. from)) in
  let levels = b.zoom -. a.zoom in
  (* What the closest one looks at goes to its place, or leaves it, as if the
     zoom did not change: it is never lost from sight. *)
  let on_ground =
    if levels >= 0.
    then 1. -. (((1. -. progress) ** 2.) *. (2. ** (-.levels *. progress)))
    else (progress ** 2.) *. (2. ** (levels *. (1. -. progress)))
  in
  { at = Lonlat.between a.at b.at on_ground
  ; height = mean a.height b.height
  ; zoom = mean a.zoom b.zoom
  ; bearing = a.bearing +. (progress *. turn ~from:a.bearing b.bearing)
  ; pitch = mean a.pitch b.pitch
  }

(* On the screen, from the one that sees the furthest *)
let pixels a b =
  let metres_per_pixel =
    156_543. *. cos (Lonlat.radians a.at.lat) /. (2. ** Float.min a.zoom b.zoom)
  in
  Distance.to_metres (Lonlat.distance a.at b.at) /. metres_per_pixel

let flight a b =
  let part large change = Float.min 1. (Float.abs change /. large) in
  let change =
    List.fold_left Float.max 0.
      [ part 200. (pixels a b)
      ; part 90. (turn ~from:a.bearing b.bearing)
      ; part 45. (b.pitch -. a.pitch)
      ]
  in
  let levels = Float.abs (b.zoom -. a.zoom) in
  Float.min 3. ((0.7 *. change) +. (0.5 *. levels))
