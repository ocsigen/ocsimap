val%shared moderation_service :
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
(** The reviews that wait for the decision of a moderator. *)
