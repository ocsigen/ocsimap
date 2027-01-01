val%shared moderation_handler :
  Os.Types.User.id -> unit -> unit -> Os.Page.content Lwt.t
(** For the moderators only. *)
