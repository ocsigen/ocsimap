open%client Ocsimap_domain
open%client Eliom.Content.Html
open%client Js_of_ocaml

let%client view_star rating =
  [Icon.view Star; Hidden.text (Notation.rating rating)]

let%client text_field text =
  let label = [%i18n S.your_opinion] in
  D.Raw.textarea
    ~a:
      [ D.a_rows 5
      ; D.a_maxlength Review.longest_text
      ; D.a_placeholder label
      ; D.a_aria "label" [label]
      ]
    (F.txt text)

let%client delete reviews close () =
  let%lwt agreed = Popup.confirm_deletion [%i18n S.delete_review_question] in
  if agreed
  then
    let%lwt () = Place_reviews.delete reviews in
    close ()
  else Lwt.return_unit

(* The review is published, even if a photo is refused or cannot be sent. *)
let%client add_photo reviews file =
  try%lwt Place_reviews.add_photo reviews file with
  | Lwt.Canceled as e -> Lwt.reraise e
  | e -> Error_report.log e; Lwt.return_false

let%client add_photos reviews files =
  let%lwt added = Lwt_list.map_s (add_photo reviews) files in
  if not (List.for_all Fun.id added)
  then Os.Msg.msg ~level:`Err [%i18n S.photos_refused];
  Lwt.return_unit

let%client explain = function
  | Review.Text_too_long -> [%i18n S.review_too_long ~n:Review.longest_text]
  | Name_missing -> [%i18n S.name_missing]
  | Too_many_today -> [%i18n S.too_many_reviews]

let%client publish reviews rating text {Photo_form.kept; chosen; _} =
  match rating with
  | None -> Lwt.return_error [%i18n S.rating_missing]
  | Some rating -> (
    match%lwt
      Place_reviews.publish reviews {rating; text = Some text}
        ~kept_photos:(kept ())
    with
    | Ok () ->
        let%lwt () = add_photos reviews (chosen ()) in
        Lwt.return_ok Lwt.return
    | Error refusal -> Lwt.return_error (explain refusal)
  )

let%client show user ({Place_reviews.place; mine; _} as reviews) =
  let mine = React.S.value mine in
  let opinion = Option.map (fun {Review.opinion; _} -> opinion) mine in
  let stars, rating =
    Choice.field Stars Rating.all ~view:view_star ~legend:[%i18n S.your_rating]
      ~name:"rating"
      ?initial:(Option.map (fun {Review.rating; _} -> rating) opinion)
  in
  let text =
    text_field
      (Option.value ~default:""
         (Option.bind opinion (fun {Review.text; _} -> text))
      )
  in
  let photos =
    Photo_form.make
      (Option.fold mine ~none:[] ~some:(fun (review : Review.t) -> review.photos)
      )
  in
  let signature =
    F.p
      [ F.small
          [ F.txt
              [%i18n S.review_signature ~name:(Os.User.fullname_of_user user)]
          ]
      ]
  in
  let delete_button close =
    match mine with
    | None -> []
    | Some _ ->
        [ Control.button ~icon:Trash [%i18n S.delete_review]
            ~a:[F.a_onclick (fun _ -> Error_report.async (delete reviews close))]
        ]
  in
  Popup_form.show ~onclose:Wanted_action.forget
    ~title:[%i18n S.my_review_of ~place:place.name]
    ~button:[%i18n S.publish]
    (fun close ->
      [ stars
      ; (text :> Html_types.form_content elt)
      ; (photos.contents :> Html_types.form_content elt)
      ; signature
      ]
      @ delete_button close
    )
    (fun () ->
      publish reviews (React.S.value rating)
        (Js.to_string (To_dom.of_textarea text)##.value)
        photos
    )
