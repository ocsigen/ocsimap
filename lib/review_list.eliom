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

(* Those published in the meantime have shifted the next ones. *)
let%client add reviews next =
  let known = ReactiveData.RList.value (fst reviews) in
  let is_new {Review.id; _} =
    List.for_all
      (fun {Review.id = other; _} -> not (Int64.equal id other))
      known
  in
  List.iter
    (fun review -> ReactiveData.RList.snoc review (snd reviews))
    (List.filter is_new next)

let%shared make place reviews =
  let list, handle = RList.create reviews in
  let contents = D.div [R.ul (RList.map [%shared review] list)] in
  Scrolling.load_more ~container:contents
    [%client
      ( fun () ->
          let known = ReactiveData.RList.value ~%list in
          let%lwt next = Reviews.find ~%place (List.length known) in
          add (~%list, ~%handle) next;
          Lwt.return (not (List.is_empty next))
        : unit -> bool Lwt.t
      )];
  let none =
    Eliom.Shared.React.S.map
      [%shared function [] -> [%i18n S.no_review] | _ :: _ -> ""]
      (RList.signal list)
  in
  F.section
    ~a:[F.a_class ["ocsimap-reviews"]]
    [F.header [F.h2 [F.txt [%i18n S.reviews]]]; contents; F.p [R.txt none]]
