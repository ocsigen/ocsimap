open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%client settle {Report.review; last; _} decision () =
  let%lwt agreed =
    match decision with
    | Report.Keep -> Lwt.return_true
    | Delete -> Popup.confirm_deletion [%i18n S.delete_reported_question]
  in
  if agreed
  then
    let%lwt () = Reports.settle review.id last decision in
    Eliom.Client.change_page ~replace:true
      ~service:Moderation_services.moderation_service () ()
  else Lwt.return_unit

let%shared button ?icon text report decision =
  Control.button ?icon text
    ~a:
      [ a_onclick
          [%client
            fun _ ->
              Error_report.async
                (settle ~%(report : Report.t) ~%(decision : Report.decision))]
      ]

let%shared report ({Report.review; place; place_name; reasons; _} as report) =
  let {Review.author; photos; _} = review in
  let photos = List.map (fun file -> {Photo.file; author}) photos in
  let reasons =
    String.concat " · "
      (List.map Notation.report_reason (List.sort_uniq compare reasons))
  in
  li
    (h2
       [Link.make [txt place_name] (Link.to_ Place_services.place_service place)]
     :: small [txt [%i18n S.reported_for ~reasons]]
     :: Review_view.make review
    @ [ Photo_gallery.view photos
      ; Control.row
          [ button [%i18n S.keep_review] report Keep
          ; button ~icon:Trash [%i18n S.delete] report Delete
          ]
      ]
    )

let%shared contents = function
  | [] -> [p [txt [%i18n S.no_report]]]
  | reports -> [ul ~a:[a_class ["ocsimap-reports"]] (List.map report reports)]
