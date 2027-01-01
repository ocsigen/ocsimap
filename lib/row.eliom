open%shared Eliom.Content.Html

let%shared list rows = D.ul ~a:[D.a_class ["ocsimap-list"]] rows

let%shared titled_list title rows =
  F.section [F.h2 ~a:[F.a_class ["ocsimap-list-title"]] [F.txt title]; list rows]

let%shared note text = F.p ~a:[F.a_class ["ocsimap-text"]] [F.txt text]

let%shared text ~title ~detail =
  F.span ~a:[F.a_class ["ocsimap-row-text"]] [F.strong title; F.small detail]

let%shared link ?trailing drawing ~title ~detail destination =
  D.li
    [ Link.make
        ~a:[F.a_class ["ocsimap-row"]]
        (drawing :: text ~title ~detail :: Option.to_list trailing)
        destination
    ]
