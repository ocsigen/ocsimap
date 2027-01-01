(** Reviews that visitors ask a moderator to read. *)

type reason = Offensive | Advertising | Personal_data | Off_topic
[@@deriving json]

val reasons : reason list

val string_of_reason : reason -> string
(** For the database: ["offensive"], ["advertising"], ["personal_data"] or
    ["off_topic"]. *)

val reason_of_string : string -> reason option

type id = int64 [@@deriving json]

type t =
  { review : Review.t
  ; place : Osm_id.t
  ; place_name : string
  ; reasons : reason list  (** One for each visitor. *)
  ; last : id  (** The last report. *)
  }
[@@deriving json]

(** What the moderator chooses. *)
type decision = Keep | Delete [@@deriving json]
