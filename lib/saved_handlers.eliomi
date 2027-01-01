open%shared Ocsimap_domain

val%shared saved_handler :
  Os.Types.User.id -> unit -> unit -> Os.Page.content Lwt.t
(** What the user has saved. *)

val%shared list_handler :
  Os.Types.User.id -> Saved_list.id -> unit -> Os.Page.content Lwt.t
(** A list of the user: those of the others do not exist for them. *)

val%shared address_handler :
  Os.Types.User.id -> User_address.kind -> unit -> Os.Page.content Lwt.t
(** Where the user gives an address. *)

val%shared sign_in :
  Os.Types.User.id option -> 'a -> 'b -> exn -> Os.Page.content Lwt.t
(** The fallback of these pages: a visitor is asked to sign in. *)
