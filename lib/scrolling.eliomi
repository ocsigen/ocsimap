(** Contents that grow when the user comes to their end. *)

val%shared load_more :
     container:[< Html_types.flow5] Eliom.Content.Html.elt
  -> (unit -> bool Lwt.t) Eliom.Client_value.t
  -> unit
(** The function adds to the [container], a D node, and returns whether there may
    be more. If it fails, the user can try again. *)
