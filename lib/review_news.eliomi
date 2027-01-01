(** Tells the pages that show a place what happens to its reviews. *)

open%shared Ocsimap_domain

val%server listen : Osm_id.t -> unit
(** The client program receives the news of this place, and no more those of the
    previous one. *)

val%server tell : Osm_id.t -> Review.news -> unit
(** Sends them to all the client programs that listen to the place, except the
    one that has made this request. *)

val%client follow : Osm_id.t -> (Review.news -> unit) -> unit
(** Calls the function for all the news of the place from now on, as long as the
    page is displayed. *)
