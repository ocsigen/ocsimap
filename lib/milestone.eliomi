(** The milestone of French roads, with its round coloured cap over a white
    stone. It is the shape of everything Ocsimap puts on the map, and of the
    panels. *)

val%shared view :
     ?number:string
  -> Colour.t
  -> Icon.t
  -> [> Html_types.svg] Eliom.Content.Html.elt
(** A milestone with an icon in its cap. The [number] is written on the stone,
    as distances are on the roads; without a number, the cap covers the stone.
    The image is decorative, as icons are. *)
