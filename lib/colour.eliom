open%shared Ocsimap_domain

type%shared t =
  | Brand
  | Family of Category.t
  | User of Tint.t
  | Route
  | Alternative_route

let%shared family_class = function
  | Category.Restaurant | Cafe | Bakery -> "ocsimap-family-food"
  | Hotel -> "ocsimap-family-sleep"
  | Museum -> "ocsimap-family-culture"
  | Station -> "ocsimap-family-transport"
  | Pharmacy -> "ocsimap-family-health"
  | Park -> "ocsimap-family-leisure"

let%shared tint_class = function
  | Tint.Blue -> "ocsimap-tint-blue"
  | Orange -> "ocsimap-tint-orange"
  | Green -> "ocsimap-tint-green"
  | Violet -> "ocsimap-tint-violet"
  | Pink -> "ocsimap-tint-pink"

let%shared css_class = function
  | Brand -> "ocsimap-colour-brand"
  | Family category -> family_class category
  | User tint -> tint_class tint
  | Route -> "ocsimap-colour-route"
  | Alternative_route -> "ocsimap-colour-alternative"
