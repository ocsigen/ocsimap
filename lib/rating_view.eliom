open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared stars rating =
  let star other =
    let css_class =
      if Rating.to_int other <= Rating.to_int rating
      then "ocsimap-star-full"
      else "ocsimap-star-empty"
    in
    span ~a:[a_class [css_class]] [Icon.view Star]
  in
  span
    ~a:
      [ a_class ["ocsimap-stars"]
      ; a_role ["img"]
      ; a_aria "label" [Notation.rating rating]
      ]
    (List.map star Rating.all)

let%shared summary {Rating.average; count} =
  span
    ~a:[a_class ["ocsimap-rating"]]
    [ strong [txt (Notation.decimal average)]
    ; Icon.view Star
    ; txt [%i18n S.reviews_count ~n:count ~many:(Notation.is_many count)]
    ]

let%shared spoken {Rating.average; _} =
  [%i18n S.rated ~rating:(Notation.decimal average)]
