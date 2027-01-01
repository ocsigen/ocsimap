(** Popups that ask for something, and stay open as long as the answer is
    refused. *)

val%client show :
     ?onclose:(unit -> unit Lwt.t)
  -> title:string
  -> button:string
  -> (   (unit -> unit Lwt.t)
      -> Html_types.form_content Eliom.Content.Html.elt list
     )
  -> (unit -> (unit -> unit Lwt.t, string) result Lwt.t)
  -> unit Lwt.t
(** The first function gives the contents of the form, as that of {!Popup.show}.
    The second one is called when the user sends it. It returns what to do once
    the popup is closed, or why the answer is refused. The [button] is disabled
    until then. Closing the popup does not cancel what is sent. *)
