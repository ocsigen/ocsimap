(** Reviews of the places in the database. *)

open Ocsimap_domain

val review :
     Review.id
     * int32
     * string option
     * int32 option
     * Os.Types.User.id
     * string
     * string
     * string option
     * string option list option
  -> Review.t
(** From its identifier, its rating, its text, its age in days, its author
    (identifier, names and picture) and the files of its photos. *)

val find : Osm_id.t -> offset:int -> limit:int -> Review.t list Lwt.t
(** The last one first. *)

val written_by : Os.Types.User.id -> Osm_id.t -> Review.t option Lwt.t
(** What a user says of a place. *)

val publish :
     Os.Types.User.id
  -> Osm_id.t
  -> Review.opinion
  -> kept_photos:string list
  -> daily_limit:int
  -> (Review.t * string list) option Lwt.t
(** Replaces what the user said of this place, if anything. The review loses its
    photos, except those whose files are given; the files of the others, that
    nothing uses any more, are returned. Does nothing and returns [None] if they
    have given their opinion of as many other places as the limit within a day. *)

val delete :
  Os.Types.User.id -> Osm_id.t -> (Review.id * string list) option Lwt.t
(** The review that there was, if any, and the files of its photos, that nothing
    uses any more. *)

val delete_of_anybody : Review.id -> (Osm_id.t * string list) option Lwt.t
(** The same, for a moderator, with the place of the review. *)

val photos : Osm_id.t -> limit:int -> Photo.t list Lwt.t
(** Those of all the reviews, the last one first. *)

val has_room_for_photo : Os.Types.User.id -> Osm_id.t -> bool Lwt.t
(** Whether the user has a review of this place, with less than
    {!Review.most_photos}. *)

val add_photo : Os.Types.User.id -> Osm_id.t -> string -> bool Lwt.t
(** Joins a file to what the user says of a place. Returns [false] if there is
    no room for it. *)
