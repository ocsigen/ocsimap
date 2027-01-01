(** Values of the domain that the database keeps in another type. *)

val decode : string -> ('a -> 'b option) -> 'a -> 'b
(** [decode what of_column value] reads what the application has written.
    @raise Failure if it cannot be read. *)

val instant : Os.Db.PGOCaml.timestamptz -> CalendarLib.Calendar.t
(** In universal time, so that two of them can be compared. *)
