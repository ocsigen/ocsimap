val%shared search_page :
  Os.Types.User.t option -> string option -> Panel.t Lwt.t
(** The search field, which suggests places and addresses, over the results of
    this query or, without a query, over the recent searches. *)
