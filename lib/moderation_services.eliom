let%server moderation_service =
  Eliom.Service.create ~path:(Eliom.Service.Path ["moderation"])
    ~meth:(Eliom.Service.Get Eliom.Parameter.unit) ()

let%client moderation_service = ~%moderation_service
