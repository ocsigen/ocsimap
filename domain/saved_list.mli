(** Lists of the places that a user saves. *)

type id = int64 [@@deriving json]
type symbol = Heart | Flag | Star | Coffee | Trees | Bicycle [@@deriving json]
type look = {name : string; symbol : symbol; tint : Tint.t} [@@deriving json]

type t =
  {id : id; look : look; places : Place.t list  (** The last one saved first. *)}
[@@deriving json]

val symbols : symbol list
(** In the order in which they are shown. *)

val string_of_symbol : symbol -> string
(** For the database: ["heart"]. *)

val symbol_of_string : string -> symbol option
(** The inverse of {!string_of_symbol}. *)

val longest_name : int
(** In characters. *)

val check : look -> look option
(** The same look, without spaces around its name. [None] if the name is empty
    or too long. *)

val marked : t list -> (look * Place.t) list
(** What the lists contain. A place that is in several of them comes once, with
    the look of one of them. *)
