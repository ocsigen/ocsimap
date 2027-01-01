(** Windows over the page. *)

val%client show :
     ?onclose:(unit -> unit Lwt.t)
  -> title:string
  -> (   (unit -> unit Lwt.t)
      -> Html_types.div_content_fun Eliom.Content.Html.elt list
     )
  -> unit Lwt.t
(** Shows what the function returns under this title, with a button to close it.
    The function is given another way to do it. [onclose] is called once the
    window is closed by either of them, but not if the user leaves the page. *)

val%client confirm_deletion : string -> bool Lwt.t
(** Asks this question: does the user agree? *)
