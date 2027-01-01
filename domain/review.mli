(** What visitors say of a place. A user has at most one review of a place. *)

type opinion = {rating : Rating.t; text : string option} [@@deriving json]

val longest_text : int
(** In characters. *)

val check : opinion -> opinion option
(** The same opinion, without spaces around its text, and without a text if it
    is empty. [None] if it is too long. *)

type id = int64 [@@deriving json]

type t =
  { id : id
  ; author : Person.t
  ; age : Elapsed.t
  ; opinion : opinion
  ; photos : string list  (** Their files. *)
  }
[@@deriving json]

val most_photos : int
(** In a review. *)

type change =
  | Published of t  (** It replaces the one that has the same identifier. *)
  | Deleted of id
[@@deriving json]

type news =
  {change : change; summary : Rating.summary option; photos : Photo.t list}
[@@deriving json]
(** What happens to the reviews of a place, then the summary and the last photos
    of those that it has. *)

type refusal =
  | Text_too_long  (** See {!check}. *)
  | Name_missing  (** A review is signed. *)
  | Too_many_today  (** By the same user. *)
[@@deriving json]

(** To somebody who publishes a review. *)
type answer = Accepted of news | Refused of refusal [@@deriving json]
