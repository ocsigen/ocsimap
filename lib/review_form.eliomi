(** The form with which users give their opinion of a place. *)

val%client show : Os.Types.User.t -> Place_reviews.t -> unit Lwt.t
(** In a popup, with the review that this user has already written, if any. *)
