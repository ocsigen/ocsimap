(** Deletion of the users in the database. *)

open Ocsimap_domain

type deleted =
  { avatar : string option
  ; photos : string list
  ; reviews : (Osm_id.t * Review.id) list
  }

val delete : Os.Types.User.id -> deleted Lwt.t
(** Deletes a user with all that they have written, or nothing if it fails. Their
    reports stay, without their author. Returns the files of their pictures,
    that nothing uses any more, and their reviews, that others may be reading. *)
