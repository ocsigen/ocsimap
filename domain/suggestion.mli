(** What the search proposes. *)

type kind = Place of Osm_id.t * Category.t | Street | Address | Town

type found =
  { name : string
  ; area : string option  (** The town, the department, or a whole address. *)
  ; kind : kind
  ; position : Lonlat.t
  }
[@@deriving json]

val equal_found : found -> found -> bool
(** Whether all their fields are equal. *)

type t = Category of Category.t | Found of found [@@deriving json]

val number : string -> (string * string) option
(** The number at the beginning of an address, and the rest:
    ["28Bis, rue de Cluny"] gives [("28 bis", "rue de Cluny")]. *)

type highlighted = {before : string; matching : string; after : string}

val highlight : query:string -> string -> highlighted option
(** The first occurrence of the query in a name, whatever the case. Accents
    count: there is nothing to highlight when they differ. *)
