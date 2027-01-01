open%shared Ocsimap_domain
open%shared Eliom.Content.Html
module%shared RList = Eliom.Shared.ReactiveData.RList

let%client report review () =
  match Os.Current_user.Opt.get_current_user () with
  | Some _ -> Report_form.show review
  | None ->
      Wanted_action.sign_in ~title:[%i18n S.report_review]
        [%i18n S.sign_in_to_report]

let%shared is_mine {Review.id; _} mine =
  Eliom.Shared.React.S.map
    [%shared
      function
      | Some {Review.id = mine; _} -> Int64.equal mine ~%id
      | None -> false]
    mine

let%shared report_button ({Review.author; _} as review) mine =
  let name = [%i18n S.report_review_of ~name:(Person.full_name author)] in
  F.span
    ~a:[R.filter_attrib (F.a_class ["ocsimap-absent"]) (is_mine review mine)]
    [ Control.icon_button Flag name
        ~a:[F.a_onclick [%client fun _ -> Error_report.async (report ~%review)]]
    ]

let%shared review mine review =
  F.li (Review_view.make review ~action:(report_button review mine))

let%client write ({Place_reviews.place; _} as reviews) () =
  match Os.Current_user.Opt.get_current_user () with
  | Some user -> Review_form.show user reviews
  | None ->
      Wanted_action.sign_in ~action:(Review place.id)
        ~title:[%i18n S.give_opinion] [%i18n S.sign_in_to_review]

let%shared button ({Place_reviews.mine; _} as reviews) ~is_wanted =
  let write =
    [%client (fun () -> Error_report.async (write ~%reviews) : unit -> unit)]
  in
  if is_wanted then ignore [%client (Eliom.Client.onload ~%write : unit)];
  let text =
    Eliom.Shared.React.S.map
      [%shared
        function
        | None -> [%i18n S.give_opinion]
        | Some _ -> [%i18n S.change_opinion]]
      mine
  in
  Control.button_with ~icon:Pencil (R.txt text)
    ~a:[F.a_onclick [%client fun _ -> ~%write ()]]

let%shared make ({Place_reviews.reviews = list; mine; _} as reviews) ~is_wanted
    =
  let contents =
    D.div [R.ul (RList.map [%shared fun other -> review ~%mine other] list)]
  in
  Scrolling.load_more ~container:contents
    [%client (fun () -> Place_reviews.load_more ~%reviews : unit -> bool Lwt.t)];
  let none =
    Eliom.Shared.React.S.map
      [%shared function [] -> [%i18n S.no_review] | _ :: _ -> ""]
      (RList.signal list)
  in
  F.section
    ~a:[F.a_class ["ocsimap-reviews"]]
    [ F.header [F.h2 [F.txt [%i18n S.reviews]]; button reviews ~is_wanted]
    ; contents
    ; F.p [R.txt none]
    ]
