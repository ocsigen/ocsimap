(** What the user asks of a route: a travel mode, with its own settings. *)

(** The compromise between speed and quiet streets. *)
type cycling_style = Fast | Balanced | Quiet

type t = Walking | Cycling of cycling_style | Driving [@@deriving json]

val cycling_styles : cycling_style list
val mode : t -> Travel_mode.t

val of_mode : Travel_mode.t -> t
(** With its usual settings. *)

val all : t list

val to_string : t -> string
(** For URLs: ["walking"], ["cycling"] for the balanced style,
    ["cycling-quiet"]. *)

val of_string : string -> t option
