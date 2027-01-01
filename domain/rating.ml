type t = One | Two | Three | Four | Five [@@deriving json]

let all = [One; Two; Three; Four; Five]
let to_int = function One -> 1 | Two -> 2 | Three -> 3 | Four -> 4 | Five -> 5
let of_int n = List.find_opt (fun rating -> to_int rating = n) all

type summary = {average : float; count : int} [@@deriving json]
