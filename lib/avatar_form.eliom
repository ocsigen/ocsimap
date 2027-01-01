open%shared Eliom.Content.Html

let%client send file cropping change () =
  let%lwt picture =
    Ot.Picture_uploader.ocaml_service_upload
      ~service:Ocsimap_services.upload_user_avatar_service ~arg:() ~cropping
      file
  in
  change picture; Lwt.return_ok Lwt.return

let%client crop_names () =
  { Ot.Picture_uploader.n_area = [%i18n S.crop_area]
  ; n_top = [%i18n S.crop_top]
  ; n_right = [%i18n S.crop_right]
  ; n_bottom = [%i18n S.crop_bottom]
  ; n_left = [%i18n S.crop_left]
  }

(* The widget measures the picture, which has to be in the page. *)
let%client ask_part preview submit =
  let reset, cropping, cropper =
    Ot.Picture_uploader.cropper
      ~image:(To_dom.of_element preview)
      ~ratio:1. ~names:(crop_names ()) ()
  in
  let%lwt () =
    Popup_form.show ~title:[%i18n S.my_photo] ~button:[%i18n S.save]
      (fun _ -> [F.div ~a:[F.a_class ["ot-pup-container"]] [preview; cropper]])
      (submit cropping)
  in
  reset (); Lwt.return_unit

let%client choose change file =
  let preview, is_readable = Photo_view.chosen ~alt:"" file in
  let%lwt is_readable = is_readable in
  if is_readable
  then ask_part preview (fun cropping -> send file cropping change)
  else (
    Os.Msg.msg ~level:`Err [%i18n S.photo_unreadable];
    Lwt.return_unit
  )

let%client chooser change =
  Control.photo_chooser ~icon:Camera [%i18n S.change_profile_picture]
    (fun file -> Error_report.async (fun () -> choose change file)
  )

let%shared make user =
  let person, set_person =
    Eliom.Shared.React.S.create (Avatar.person_of_user user)
  in
  let change =
    [%client
      ( fun picture ->
          ~%set_person
            { (React.S.value ~%person) with
              Ocsimap_domain.Person.picture = Some picture
            }
        : string -> unit
      )]
  in
  F.div
    ~a:[F.a_class ["ocsimap-avatar-form"]]
    [ R.node
        (Eliom.Shared.React.S.map ~eq:[%shared ( == )] [%shared Avatar.make]
           person
        )
    ; F.div
        [ F.strong [F.txt (Os.User.fullname_of_user user)]
        ; C.node [%client (chooser ~%change : Html_types.div_content elt)]
        ]
    ]
