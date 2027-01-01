(** What visitors say of a place. *)

type id = int64 [@@deriving json]

type t =
  { id : id
  ; author : Person.t
  ; age : Elapsed.t
  ; rating : Rating.t
  ; text : string option
  }
[@@deriving json]
