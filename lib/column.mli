(** Values of the domain that the database keeps as text. *)

val decode : string -> (string -> 'a option) -> string -> 'a
(** [decode what of_string string] reads what the application has written.
    @raise Failure if it cannot be read. *)
