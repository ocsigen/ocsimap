(** What visitors wanted to do with a place when they had to sign in. The page,
    which then starts again, goes on with it. *)

open%shared Ocsimap_domain

type%shared t = Save of Osm_id.t | Review of Osm_id.t

val%client sign_in : t -> title:string -> reason:string -> unit Lwt.t
(** Asks the user to sign in, in a popup that says why. *)

val%server is_wanted : t -> bool
(** Whether the user has signed in to do this, and given their name. Call
    {!forget} once it is done. *)

val%client forget : unit -> unit Lwt.t
