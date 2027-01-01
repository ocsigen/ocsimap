open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared make ?action {Review.author; age; opinion = {rating; text}; _} =
  header
    ([ Avatar.make author
     ; div
         [ strong [txt (Person.full_name author)]
         ; small [txt (Notation.elapsed age)]
         ]
     ; Rating_view.stars rating
     ]
    @ Option.to_list action
    )
  :: List.map (fun text -> p [txt text]) (Option.to_list text)
