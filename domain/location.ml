type t = {position : Lonlat.t; margin : Distance.t}

let exact position = {position; margin = Distance.of_metres 0.}
let position {position; _} = position
let is_rough {margin; _} = Distance.to_metres margin > 200.
let bounds {position; margin} = Bounds.around position margin
