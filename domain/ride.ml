(* The route is cut into steps of the same length, which do not last the same
   time. The arrays have a value for each end of a step. *)
type t =
  { route : Route.t
  ; path : Lonlat.t array
  ; distances : float array  (** Of the points of the path, from the start. *)
  ; step : float  (** In metres, like all the distances here. *)
  ; times : float array  (** Of the film. *)
  ; headings : float array
  ; bearings : float array  (** Those of the camera, smoother. *)
  ; zoom : float
  }

(* In metres per second. Nobody can look at more: a film that is too long goes
   faster, and sees the ground from higher. *)
let usual_speed = 30.
let shortest = 12.
let longest = 75.
let close_zoom = 19.2
let far_zoom = 15.

(* The traveller is near the bottom of the window, to see further. *)
let pitch = 65.
let height = 0.28
let steps_per_second = 20
let degrees_per_second = 28.
let most_milestones = 10.
let last values = values.(Array.length values - 1)
let duration {times; _} = last times
let mean a b ratio = a +. (ratio *. (b -. a))

(* Where x is in an increasing array: after which value, and how far from it to
   the next one. *)
let find values x =
  let rec search low high =
    if high - low <= 1
    then low
    else
      let middle = (low + high) / 2 in
      if values.(middle) <= x then search middle high else search low middle
  in
  let i = search 0 (Array.length values - 1) in
  let length = values.(i + 1) -. values.(i) in
  let ratio = if length > 0. then (x -. values.(i)) /. length else 0. in
  i, Float.max 0. (Float.min 1. ratio)

let position path distances distance =
  let i, ratio = find distances distance in
  Lonlat.between path.(i) path.(i + 1) ratio

(* The bearing of the road *)
let direction path distances distance =
  let i, _ = find distances distance in
  let (a : Lonlat.t), (b : Lonlat.t) = path.(i), path.(i + 1) in
  let east = (b.lon -. a.lon) *. cos (Lonlat.radians a.lat) in
  Float.atan2 east (b.lat -. a.lat) *. 180. /. Float.pi

(* The sums of the first values: there is one more than values *)
let sums values =
  let sums = Array.make (Array.length values + 1) 0. in
  Array.iteri (fun i value -> sums.(i + 1) <- sums.(i) +. value) values;
  sums

(* The mean of the values around each one *)
let smooth radius values =
  let sums = sums values in
  let mean_around i _ =
    let first = Int.max 0 (i - radius)
    and next = Int.min (Array.length values) (i + radius + 1) in
    (sums.(next) -. sums.(first)) /. float (next - first)
  in
  Array.mapi mean_around values

(* Without going from 359 degrees to 0 *)
let unwind directions =
  let previous = ref directions.(0) in
  Array.map
    (fun direction ->
      previous := !previous +. Viewpoint.turn ~from:!previous direction;
      !previous
    )
    directions

(* How long each step lasts: more in the bends, where the camera turns, and at
   both ends, where the traveller starts and stops. *)
let durations bearings =
  let steps = Array.length bearings - 1 in
  let straight = 1. /. float steps_per_second in
  let in_bend i =
    let turn = Float.abs (bearings.(i + 1) -. bearings.(i)) in
    Float.max straight (turn /. degrees_per_second)
  in
  let from_end i duration =
    let nearest = Int.min i (steps - 1 - i) in
    let speed = sqrt ((float nearest +. 0.5) /. float steps_per_second) in
    duration /. Float.min 1. speed
  in
  Array.mapi from_end (smooth (steps_per_second / 2) (Array.init steps in_bend))

let is_possible {Route.path; _} =
  match path with
  | [] -> false
  | first :: others ->
      List.exists (fun position -> not (Lonlat.equal first position)) others

let rec without_repeats = function
  | a :: (b :: _ as path) when Lonlat.equal a b -> without_repeats path
  | a :: path -> a :: without_repeats path
  | [] -> []

let film route path =
  let metres i a = Distance.to_metres (Lonlat.distance a path.(i + 1)) in
  let distances =
    sums (Array.mapi metres (Array.sub path 0 (Array.length path - 1)))
  in
  let length = last distances in
  let seconds =
    Float.max shortest (Float.min longest (length /. usual_speed))
  in
  let steps = Float.to_int seconds * steps_per_second in
  let step = length /. float steps in
  let directions =
    unwind
      (Array.init (steps + 1) (fun i ->
           direction path distances (float i *. step)
       )
      )
  in
  let bearings = smooth steps_per_second (smooth steps_per_second directions) in
  let speed = length /. seconds in
  let levels = Float.log2 (Float.max 1. (speed /. usual_speed)) in
  { route
  ; path
  ; distances
  ; step
  ; times = sums (durations bearings)
  ; headings = smooth (steps_per_second / 5) directions
  ; bearings
  ; zoom = Float.max far_zoom (close_zoom -. levels)
  }

let make ({Route.path; _} as route) =
  match without_repeats path with
  | [] | [_] -> None
  | _ :: _ :: _ as path -> Some (film route (Array.of_list path))

type moment =
  { position : Lonlat.t
  ; heading : float
  ; viewpoint : Viewpoint.t
  ; distance_left : Distance.t
  ; time_left : Duration.t
  }

let at {route; path; distances; step; times; headings; bearings; zoom} time =
  let i, ratio = find times time in
  let value values = mean values.(i) values.(i + 1) ratio in
  let distance = (float i +. ratio) *. step in
  let position = position path distances distance in
  let left = 1. -. (distance /. last distances) in
  { position
  ; heading = value headings
  ; viewpoint = {at = position; height; zoom; bearing = value bearings; pitch}
  ; distance_left = Distance.of_metres (left *. Distance.to_metres route.length)
  ; time_left =
      Duration.of_seconds
        (left *. 60. *. float (Duration.to_minutes route.duration))
  }

(* 1, 2, 5, 10, 20, 50... *)
let rec spacing ?(power = 1.) length =
  let is_enough metres = length /. metres <= most_milestones in
  match List.find_opt is_enough [power; 2. *. power; 5. *. power] with
  | Some metres -> metres
  | None -> spacing ~power:(10. *. power) length

let milestones {route; path; distances; _} =
  let length = Distance.to_metres route.length in
  let spacing = Float.max 100. (spacing length) in
  let count = Float.to_int (Float.ceil (length /. spacing)) - 1 in
  List.init (Int.max 0 count) (fun i ->
      let left = float (i + 1) *. spacing in
      ( position path distances (last distances *. (1. -. (left /. length)))
      , Distance.of_metres left )
  )
