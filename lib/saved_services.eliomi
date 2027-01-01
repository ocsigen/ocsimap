open%shared Ocsimap_domain

val%shared saved_service :
  ( unit
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithoutSuffix]
  , unit
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** What the user has saved: their addresses, and their lists of places. *)

val%shared list_service :
  ( Saved_list.id
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithSuffix]
  , [`One of Saved_list.id] Eliom.Parameter.param_name
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** The places of a list. *)

val%shared address_service :
  ( User_address.kind
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithSuffix]
  , [`One of User_address.kind] Eliom.Parameter.param_name
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** Where the user gives their home or their work. *)
