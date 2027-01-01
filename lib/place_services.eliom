let%server place_service =
  Eliom.Service.create
    ~path:(Eliom.Service.Path ["place"; ""])
    ~meth:
      (Eliom.Service.Get Eliom.Parameter.(suffix (Url_parameter.osm_id "id")))
    ()

let%server point_service =
  Eliom.Service.create
    ~path:(Eliom.Service.Path ["point"; ""])
    ~meth:
      (Eliom.Service.Get
         Eliom.Parameter.(suffix (Url_parameter.position "position"))
      )
    ()

let%client place_service = ~%place_service
let%client point_service = ~%point_service
