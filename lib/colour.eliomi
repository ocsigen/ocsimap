(** Colours of milestones, of the caps of panels and of avatars. *)

open%shared Ocsimap_domain

type%shared t =
  | Brand
  | Family of Category.t
      (** Categories of the same family (eating, sleeping, culture...) share
          their colour, on the map too. *)
  | User of Tint.t
  | Route
  | Alternative_route

val%shared css_class : t -> string
