(** What everybody can see of a user. *)

type t =
  { first_name : string
  ; last_name : string
  ; picture : string option  (** The name of its file. *)
  ; tint : Tint.t
  }
[@@deriving json]

val full_name : t -> string

val initials : t -> string
(** The first letters of both names. *)
