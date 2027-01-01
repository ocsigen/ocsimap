let%server saved_service =
  Eliom.Service.create ~path:(Eliom.Service.Path ["saved"])
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let%server list_service =
  Eliom.Service.create
    ~path:(Eliom.Service.Path ["list"; ""])
    ~meth:(Eliom.Service.Get Eliom.Parameter.(suffix (int64 "id")))
    ()

let%client saved_service = ~%saved_service
let%client list_service = ~%list_service
