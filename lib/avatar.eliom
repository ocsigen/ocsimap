open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared person user =
  { Person.first_name = Os.User.firstname_of_user user
  ; last_name = Os.User.lastname_of_user user
  ; tint = Tint.of_userid (Os.User.userid_of_user user)
  }

let%shared make user =
  let person = person user in
  let a =
    [ a_class ["ocsimap-avatar"; Colour.css_class (User person.tint)]
    ; a_title (Person.full_name person)
    ; a_aria "hidden" ["true"]
    ]
  in
  match Os.User.avatar_uri_of_user user with
  | Some src -> img ~a ~alt:"" ~src ()
  | None -> span ~a [txt (Person.initials person)]
