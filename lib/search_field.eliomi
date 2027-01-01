(** A field that suggests what the user may be looking for. *)

open%shared Ocsimap_domain

val%shared find : string -> Lonlat.t -> Suggestion.found list Lwt.t
(** The places and the addresses that a query may mean, near this position. *)

val%shared suggest : string -> Lonlat.t -> Suggestion.t list Lwt.t
(** The same, after the categories of places. *)

(** What the user has typed, or a suggestion. *)
type%shared choice = Text of string | Suggestion of Suggestion.t

val%shared make :
     ?a:Html_types.input_attrib Eliom.Content.Html.attrib list
  -> ?focus:bool
  -> ?value:string
  -> label:string
  -> find:(string -> Suggestion.t list Lwt.t) Eliom.Client_value.t
  -> (choice -> unit Lwt.t) Eliom.Client_value.t
  -> [> Html_types.div] Eliom.Content.Html.elt
(** Suggests what [find] returns, and calls the last function when the user
    chooses a suggestion, or presses Enter. The suggestions chosen are added to
    {!Search_recents}. [a] is for the input. By default, it has no [value], and
    does not take the [focus]. *)
