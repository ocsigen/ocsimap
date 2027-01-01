(** Choosing one of several values, all visible: radio buttons. *)

open%shared Eliom.Content.Html

(** Short choices side by side, or [Cards] with several lines. With [Stars], what
    comes before the choice shines too. *)
type%shared style = Tabs | Pills | Cards | Stars

type%shared t =
  { checked : bool Eliom.Shared.React.S.t
  ; choose : (unit -> unit) Eliom.Client_value.t
        (** Called when the user prefers it: it must then become the only one
            that is [checked]. *)
  ; contents : Html_types.span_content_fun elt list
  }

val%shared make :
  style -> legend:string -> name:string -> t list -> [> Html_types.fieldset] elt
(** The [legend] is for assistive technologies only. The [name] must be
    different for each group of the page. *)

val%client field :
     style
  -> legend:string
  -> name:string
  -> view:('a -> Html_types.span_content_fun Eliom.Content.Html.elt list)
  -> ?initial:'a
  -> 'a list
  -> [> Html_types.fieldset] Eliom.Content.Html.elt * 'a option React.S.t
(** For a form, with what the user has chosen. By default, nothing is at the
    beginning. *)
