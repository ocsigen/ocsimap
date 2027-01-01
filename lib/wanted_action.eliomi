(** What visitors wanted to do with a place or a point when they had to sign in.
    The page, which then starts again, goes on with it. *)

open%shared Ocsimap_domain

type%shared t = Save of Spot.t | Review of Osm_id.t

val%client sign_in : ?action:t -> title:string -> string -> unit Lwt.t
(** Asks the user to sign in, in a popup that gives this reason. By default, the
    page that starts again does nothing by itself. *)

val%server is_wanted : t -> bool
(** Whether the user has signed in to do this, and given their name. Call
    {!forget} once it is done. *)

val%client forget : unit -> unit Lwt.t
