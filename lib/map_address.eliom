let%server at =
  Eliom.Parameter.make_non_localized_parameters ~prefix:"ocsimap" ~name:"at"
    (Url_parameter.camera "at")

let%client at = ~%at

let%shared camera () =
  Option.join (Eliom.Parameter.get_non_localized_get_parameters at)

let%client write camera =
  let nl_params =
    Eliom.Parameter.(add_nl_parameter empty_nl_params_set at (Some camera))
  in
  Eliom.Client.change_url ~replace:true ~service:Eliom.Service.reload_action
    ~nl_params ()
