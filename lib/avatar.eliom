open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%shared make person =
  let a =
    [ a_class ["ocsimap-avatar"; Colour.css_class (User person.Person.tint)]
    ; a_title (Person.full_name person)
    ; a_aria "hidden" ["true"]
    ]
  in
  match person.picture with
  | Some picture ->
      img ~a ~alt:"" ~src:(Os.User.avatar_uri_of_avatar picture) ()
  | None -> span ~a [txt (Person.initials person)]

let%shared person_of_user user =
  { Person.first_name = Os.User.firstname_of_user user
  ; last_name = Os.User.lastname_of_user user
  ; picture = Os.User.avatar_of_user user
  ; tint = Tint.of_userid (Os.User.userid_of_user user)
  }

let%shared of_user user = make (person_of_user user)

let%server delete_file = function
  | None -> Lwt.return_unit
  | Some file ->
      Uploaded_file.delete (Filename.concat !Ocsimap_config.avatar_dir file)
