(** Lists of choices, one of which is selected. *)

type 'a t = {before : 'a list; selected : 'a; after : 'a list}
(** In order: [before], [selected], then [after]. *)

val to_list : 'a t -> 'a list
(** All the choices. *)

val rank : 'a t -> int
(** Of the selected choice, from 0. *)

val others : 'a t -> 'a list
(** The choices that are not selected. *)

val select : int -> 'a t -> 'a t
(** The same choices, the one of this rank being selected. Nothing changes if
    there is none. *)

val select_other : int -> 'a t -> 'a t
(** The same, but the rank is the one in {!others}. *)
