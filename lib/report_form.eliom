open%client Ocsimap_domain
open%client Eliom.Content.Html

let%client report {Review.id; _} = function
  | None -> Lwt.return_error [%i18n S.reason_missing]
  | Some reason ->
      let%lwt is_reported = Reports.add id reason in
      Lwt.return
        ( if is_reported
          then
            Ok
              (fun () ->
                Os.Msg.msg [%i18n S.thanks_for_report];
                Lwt.return_unit
              )
          else Error [%i18n S.too_many_reports]
        )

let%client show review =
  let reasons, reason =
    Choice.field Cards Report.reasons ~name:"reason"
      ~legend:[%i18n S.report_reason] ~view:(fun reason ->
        [F.txt (Notation.report_reason reason)]
    )
  in
  Popup_form.show ~title:[%i18n S.report_review] ~button:[%i18n S.report]
    (fun _ -> [F.p [F.txt [%i18n S.report_explanation]]; reasons])
    (fun () -> report review (React.S.value reason))
