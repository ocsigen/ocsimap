(** What the page of a place knows of its reviews. It changes when
    somebody publishes one. *)

open%shared Ocsimap_domain

type%shared t = private
  { place : Place.t
  ; rating : Rating.summary option Eliom.Shared.React.S.t
  ; mine : Review.t option Eliom.Shared.React.S.t
  ; reviews : Review.t Eliom.Shared.ReactiveData.RList.t
  ; photos : Photo.t list Eliom.Shared.React.S.t
        (** The last ones, of all the reviews. *)
  ; append : (Review.t list -> unit) Eliom.Client_value.t
  ; receive : (Review.news -> unit) Eliom.Client_value.t
  ; change_mine : (Review.t option -> unit) Eliom.Client_value.t
  }

val%shared make : Place.t -> Reviews.state -> t

val%client load_more : t -> bool Lwt.t
(** Adds the next reviews to the list. Returns whether there were some. *)

val%client publish :
  t -> Review.opinion -> kept_photos:string list -> bool Lwt.t
(** Publishes the opinion of the user, and keeps only these photos among those
    that the review has. Returns [false] if they have published too many of them
    today. *)

val%client delete : t -> unit Lwt.t
(** Deletes the review of the user. *)

val%client add_photo : t -> Js_of_ocaml.File.file Js_of_ocaml.Js.t -> bool Lwt.t
(** Joins a picture to the review of the user, or returns [false] if the server
    refuses it. *)
