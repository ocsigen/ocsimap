open%shared Ocsimap_domain

val%shared search_service :
  ( string option
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithoutSuffix]
  , [`One of string] Eliom.Parameter.param_name
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** The search field, with the results of the search if there is one. *)

val%shared category_service :
  ( Category.t
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithSuffix]
  , [`One of Category.t] Eliom.Parameter.param_name
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** The places of a category on the part of the map displayed. *)
