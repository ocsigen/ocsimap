type 'a t = {before : 'a list; selected : 'a; after : 'a list}

let to_list {before; selected; after} = before @ (selected :: after)
let rank {before; _} = List.length before
let others {before; after; _} = before @ after

let select rank selection =
  let choices = to_list selection in
  match List.drop rank choices with
  | selected :: after when rank >= 0 ->
      {before = List.take rank choices; selected; after}
  | _ -> selection

let select_other rank ({before; _} as selection) =
  select (if rank < List.length before then rank else rank + 1) selection
