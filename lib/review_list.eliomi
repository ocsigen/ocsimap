(** The reviews of a place, in its page. *)

val%shared make :
     Place_reviews.t
  -> is_wanted:bool
  -> [> Html_types.section] Eliom.Content.Html.elt
(** With a button to write one, or to change that of the user. The form opens by
    itself if it [is_wanted]. The next reviews are loaded when the user comes to
    the end of the list. *)
