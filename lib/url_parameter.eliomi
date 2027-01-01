(** Types of the domain in URLs. A URL that does not contain a correct value
    does not exist. *)

open%server Ocsimap_domain

type%server 'a t :=
     string
  -> ( 'a
     , [`WithoutSuffix]
     , [`One of 'a] Eliom.Parameter.param_name
     )
     Eliom.Parameter.params_type

val%server camera : Camera.t option t
(** The only one that is ignored when it is not correct. *)

val%server position : Lonlat.t t
val%server osm_id : Osm_id.t t
val%server category : Category.t t
val%server endpoint : Endpoint.t t
val%server route_profile : Route_profile.t t
val%server address_kind : User_address.kind t
