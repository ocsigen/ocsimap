open%shared Ocsimap_domain

val%shared place_service :
  ( Osm_id.t
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithSuffix]
  , [`One of Osm_id.t] Eliom.Parameter.param_name
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** The page of a place: [/place/w56640163]. *)

val%shared point_service :
  ( Lonlat.t
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithSuffix]
  , [`One of Lonlat.t] Eliom.Parameter.param_name
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** Any point of the map: [/point/48.85066,2.34374]. *)
