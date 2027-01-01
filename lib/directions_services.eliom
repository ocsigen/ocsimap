open%shared Ocsimap_domain

let%server directions_service =
  Eliom.Service.create ~path:(Eliom.Service.Path ["dir"])
    ~meth:
      (Eliom.Service.Get
         Eliom.Parameter.(
           opt (Url_parameter.endpoint "from")
           ** opt (Url_parameter.endpoint "to")
           ** opt (Url_parameter.route_profile "mode")
         )
      )
    ()

let%client directions_service = ~%directions_service

type%shared request =
  { origin : Endpoint.t option
  ; destination : Endpoint.t option
  ; profile : Route_profile.t
  }

let%shared parameters {origin; destination; profile} =
  origin, (destination, Some profile)

let%shared link request = Link.to_ directions_service (parameters request)

let%shared link_to destination =
  link {origin = Some Here; destination = Some destination; profile = Walking}
