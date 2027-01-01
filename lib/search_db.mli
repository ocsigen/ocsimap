(** Search by name in the database, whatever the case and the accents, and in
    spite of small mistakes. *)

open Ocsimap_domain

val find : string -> near:Lonlat.t -> limit:int -> Suggestion.found list Lwt.t
(** The best first: what looks like the query, is well known, or not far. *)

val categories : (Category.t * string) list -> string -> Category.t list Lwt.t
(** Those whose label starts with the query. *)
