(** Places of OpenStreetMap, as [osmium export] writes them. *)

val to_copy : Yojson.Safe.t -> string option
(** The line of a place for the [COPY] command of PostgreSQL, from its GeoJSON
    object. [None] if it has no name, no known category, or is private. *)
