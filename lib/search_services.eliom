let%server search_service =
  Eliom.Service.create ~path:(Eliom.Service.Path ["search"])
    ~meth:(Eliom.Service.Get Eliom.Parameter.(opt (string "q")))
    ()

let%server category_service =
  Eliom.Service.create
    ~path:(Eliom.Service.Path ["category"; ""])
    ~meth:
      (Eliom.Service.Get
         Eliom.Parameter.(suffix (Url_parameter.category "category"))
      )
    ()

let%client search_service = ~%search_service
let%client category_service = ~%category_service
