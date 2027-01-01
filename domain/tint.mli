(** Colours of the avatars of the users. *)

type t = Blue | Orange | Green | Violet | Pink [@@deriving json]

val of_userid : int64 -> t
(** Always the same for a user. *)
