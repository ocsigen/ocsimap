open%shared Ocsimap_domain

val%shared directions_service :
  ( Endpoint.t option * (Endpoint.t option * Route_profile.t option)
  , unit
  , Eliom.Service.get
  , Eliom.Service.att
  , Eliom.Service.non_co
  , Eliom.Service.non_ext
  , Eliom.Service.reg
  , [`WithoutSuffix]
  , [`One of Endpoint.t] Eliom.Parameter.param_name
    * ( [`One of Endpoint.t] Eliom.Parameter.param_name
      * [`One of Route_profile.t] Eliom.Parameter.param_name
      )
  , unit
  , Eliom.Service.non_ocaml
  )
  Eliom.Service.t
(** How to go from a stop to another: [/dir?from=here&to=w56640163&mode=cycling].
    The page asks for the end that is missing. *)

type%shared request =
  { origin : Endpoint.t option
  ; destination : Endpoint.t option
  ; profile : Route_profile.t
  }
(** What the address of the page says. *)

val%shared parameters :
  request -> Endpoint.t option * (Endpoint.t option * Route_profile.t option)
(** Those of {!directions_service}. *)

val%shared link : request -> Link.t

val%shared from_here : Endpoint.t option -> Link.t
(** From where the device is, in the way that the user prefers. *)
