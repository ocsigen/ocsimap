let%shared attribute is_waiting =
  Eliom.Content.Html.(R.filter_attrib (F.a_aria "busy" ["true"]) is_waiting)

let%client during set_waiting f =
  set_waiting true;
  Lwt.finalize f (fun () -> set_waiting false; Lwt.return_unit)
