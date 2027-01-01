type t =
  { id : Osm_id.t
  ; name : string
  ; category : Category.t
  ; position : Lonlat.t
  ; address : string option
  ; rating : Rating.summary option
  }
[@@deriving json]

type opening = Known of Opening.t | As_written of string [@@deriving json]

type details =
  { opening : opening option
  ; website : Website.t option
  ; wheelchair : Wheelchair.t option
  }
[@@deriving json]
