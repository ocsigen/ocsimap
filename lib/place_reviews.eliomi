(** What the page of a place knows of its reviews. It changes when the user
    publishes one. *)

open%shared Ocsimap_domain

type%shared t = private
  { place : Place.t
  ; rating : Rating.summary option Eliom.Shared.React.S.t
  ; mine : Review.t option Eliom.Shared.React.S.t
  ; reviews : Review.t Eliom.Shared.ReactiveData.RList.t
  ; append : (Review.t list -> unit) Eliom.Client_value.t
  ; receive : (Review.news -> unit) Eliom.Client_value.t
  ; change_mine : (Review.t option -> unit) Eliom.Client_value.t
  }

val%shared make : Place.t -> Reviews.state -> t

val%client load_more : t -> bool Lwt.t
(** Adds the next reviews to the list. Returns whether there were some. *)

val%client publish : t -> Review.opinion -> bool Lwt.t
(** Publishes the opinion of the user, or returns [false] if they have published
    too many of them today. *)

val%client delete : t -> unit Lwt.t
(** Deletes the review of the user. *)
