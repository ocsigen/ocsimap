open%shared Ocsimap_domain

val%shared search_handler :
  Os.Types.User.id option -> string option -> unit -> Os.Page.content Lwt.t
(** What a query finds or, without a query, the recent searches. *)

val%shared category_handler :
  Os.Types.User.id option -> Category.t -> unit -> Os.Page.content Lwt.t
(** The places of a category that the map shows. *)
