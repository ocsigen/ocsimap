(** What a user chooses once for all. *)

(** [System] is the theme of their device. *)
type theme = System | Light | Dark [@@deriving json]

type t = {theme : theme; mode : Travel_mode.t} [@@deriving json]
(** [mode] is how they usually travel. *)

val default : t
(** That of a user who has chosen nothing, and of the visitors. *)

val themes : theme list

val string_of_theme : theme -> string
(** For the pages and the database: ["system"], ["light"] or ["dark"]. *)

val theme_of_string : string -> theme option

type change = Theme of theme | Mode of Travel_mode.t [@@deriving json]

val apply : change -> t -> t
