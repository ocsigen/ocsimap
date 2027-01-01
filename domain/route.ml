type t = {duration : Duration.t; length : Distance.t; path : Lonlat.t list}

let between (a : Lonlat.t) (b : Lonlat.t) ratio =
  { Lonlat.lon = a.lon +. (ratio *. (b.lon -. a.lon))
  ; lat = a.lat +. (ratio *. (b.lat -. a.lat))
  }

let metres a b = Distance.to_metres (Lonlat.distance a b)

let length path =
  let rec add length = function
    | a :: (b :: _ as path) -> add (length +. metres a b) path
    | [_] | [] -> length
  in
  add 0. path

let rec at distance = function
  | [] -> None
  | [last] -> Some last
  | a :: (b :: _ as path) ->
      let step = metres a b in
      if distance <= step && step > 0.
      then Some (between a b (distance /. step))
      else at (distance -. step) path

(* The steps of a path, whatever their direction *)
module Steps = Set.Make (struct
  type t = Lonlat.t * Lonlat.t

  let compare (a, b) (c, d) =
    match Lonlat.compare a c with 0 -> Lonlat.compare b d | order -> order
end)

let step a b = if Lonlat.compare a b <= 0 then a, b else b, a

let rec add_steps steps = function
  | a :: (b :: _ as path) -> add_steps (Steps.add (step a b) steps) path
  | [_] | [] -> steps

(* The parts of a path without the steps that are shared *)
let own_parts shared path =
  let rec split parts part = function
    | a :: (b :: _ as path) when Steps.mem (step a b) shared ->
        split (part :: parts) [b] path
    | _ :: (b :: _ as path) -> split parts (b :: part) path
    | [_] | [] -> part :: parts
  in
  match path with [] -> [] | start :: _ -> split [] [start] path

let middle ~others {path; _} =
  let shared =
    List.fold_left
      (fun steps {path; _} -> add_steps steps path)
      Steps.empty others
  in
  let longest ((longest_length, _) as longest) part =
    let length = length part in
    if length > longest_length then length, part else longest
  in
  match List.fold_left longest (0., []) (own_parts shared path) with
  | _, [] -> at (length path /. 2.) path
  | length, part -> at (length /. 2.) part
