val%shared search_handler :
  Os.Types.User.id option -> string option -> unit -> Os.Page.content Lwt.t
(** What a query finds or, without a query, the recent searches. *)
