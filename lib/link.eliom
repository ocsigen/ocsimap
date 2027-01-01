type%shared t =
  | To :
      { service :
          ( 'params
          , unit
          , Eliom.Service.get
          , _
          , _
          , _
          , _
          , [< `WithSuffix | `WithoutSuffix]
          , _
          , unit
          , Eliom.Service.non_ocaml
          )
          Eliom.Service.t
      ; params : 'params
      }
      -> t

let%shared to_ service params = To {service; params}

let%shared make ?a contents (To {service; params}) =
  Eliom.Content.Html.F.a ?a ~service contents params

let%client follow (To {service; params}) =
  Eliom.Client.change_page ~service params ()
