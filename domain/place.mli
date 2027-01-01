(** Places of the map. *)

type t =
  { id : Osm_id.t
  ; name : string
  ; category : Category.t
  ; position : Lonlat.t
  ; address : string option
  ; rating : Rating.summary option  (** [None] before the first review. *)
  }
[@@deriving json]
(** What lists and markers show. *)

type opening =
  | Known of Opening.t
  | As_written of string  (** Too complicated to be understood. *)
[@@deriving json]

type details =
  { opening : opening option
  ; website : Website.t option
  ; wheelchair : Wheelchair.t option
  }
[@@deriving json]
(** What the page of a place adds. [None] is for what is not known. *)
