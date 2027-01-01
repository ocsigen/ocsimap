open%shared Ocsimap_domain
open%shared Eliom.Content.Html
module%shared RList = Eliom.Shared.ReactiveData.RList

let%shared review {Review.author; age; opinion = {rating; text}; _} =
  F.li
    (F.header
       [ Avatar.make author
       ; F.div
           [ F.strong [F.txt (Person.full_name author)]
           ; F.small [F.txt (Notation.elapsed age)]
           ]
       ; Rating_view.stars rating
       ]
    :: List.map (fun text -> F.p [F.txt text]) (Option.to_list text)
    )

let%client write ({Place_reviews.place; _} as reviews) () =
  match Os.Current_user.Opt.get_current_user () with
  | Some user -> Review_form.show user reviews
  | None ->
      Wanted_action.sign_in (Review place.id) ~title:[%i18n S.give_opinion]
        ~reason:[%i18n S.sign_in_to_review]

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

let%shared make ({Place_reviews.reviews = list; _} as reviews) ~is_wanted =
  let contents = D.div [R.ul (RList.map [%shared review] list)] in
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
