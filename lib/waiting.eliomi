(** Shows that what the user has asked for is on its way. *)

val%shared attribute :
  bool Eliom.Shared.React.S.t -> [> Html_types.aria] Eliom.Content.Html.attrib
(** For the element where the user waits. *)

val%client during : (bool -> unit) -> (unit -> 'a Lwt.t) -> 'a Lwt.t
(** Calls the function. The signal, given by its setter, is true until it
    answers or fails. *)
