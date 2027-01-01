open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared summary {Rating.average; count} =
  span
    ~a:[a_class ["ocsimap-rating"]]
    [ strong [txt (Notation.decimal average)]
    ; Icon.view Star
    ; txt [%i18n S.reviews_count ~n:count ~many:(Notation.is_many count)]
    ]

let%shared spoken {Rating.average; _} =
  [%i18n S.rated ~rating:(Notation.decimal average)]
