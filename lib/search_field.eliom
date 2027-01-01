open%shared Ocsimap_domain
open%shared Eliom.Content.Html
open%client Js_of_ocaml

let%rpc find (query : string) (near : Lonlat.t) : Suggestion.found list Lwt.t =
  Search_db.find query ~near ~limit:8

let%rpc suggest (query : string) (near : Lonlat.t) : Suggestion.t list Lwt.t =
  let labels =
    List.map
      (fun category -> category, Notation.category ~many:true category)
      Category.all
  in
  let%lwt categories, found =
    Lwt.both (Search_db.categories labels query) (find query near)
  in
  Lwt.return
    (List.map (fun category -> Suggestion.Category category) categories
    @ List.map (fun found -> Suggestion.Found found) found
    )

type%shared choice = Text of string | Suggestion of Suggestion.t

(* What the list of the suggestions contains *)
type%shared item =
  | Typed of string
  | Suggested of {query : string; suggestion : Suggestion.t}

let%shared text_of_item = function
  | Typed text -> text
  | Suggested {suggestion; _} -> Suggestion_view.name suggestion

let%client view_item = function
  | Typed text -> [F.txt text]
  | Suggested {query; suggestion} -> Suggestion_view.contents ~query suggestion

let%client items find query =
  let%lwt suggestions = find query in
  Lwt.return
    (List.map (fun suggestion -> Suggested {query; suggestion}) suggestions)

let%client remember = function
  | Suggestion.Category _ -> ()
  | Found found ->
      Lwt.async (fun () ->
          try%lwt Search_recents.add found
          with e -> Error_report.log e; Lwt.return_unit
      )

let%client has_focus input =
  Js.Opt.case
    Dom_html.document##.activeElement
    (fun () -> false)
    (fun element -> element == (To_dom.of_input input :> Dom_html.element Js.t))

(* The value changes when the user chooses, but also when they leave the field,
   which is not a choice. *)
let%client choose follow input = function
  | Some item when has_focus input -> (
    match item with
    | Typed text -> follow (Text text)
    | Suggested {suggestion; _} ->
        remember suggestion;
        follow (Suggestion suggestion)
  )
  | Some _ | None -> Lwt.return_unit

let%shared make ?(a = []) ?(focus = false) ?value ~label ~find follow =
  let widget, input, (item, _) =
    Ot.Autocomplete.make ~delay:0.1 ~min_length:2 ~list_label:[%i18n S.search]
      ~a_inp:
        ([ D.a_class ["ocsimap-search-field"]
         ; D.a_input_type `Search
         ; D.a_placeholder label
         ; D.a_aria "label" [label]
         ]
        @ a
        )
      ?value:(Option.map (fun text -> Typed text) value)
      ~of_string:
        [%client (fun text -> Some (Typed text) : string -> item option)]
      ~render:[%client (view_item : item -> Html_types.div_content elt list)]
      ~to_string:[%shared text_of_item]
      [%client (items ~%find : string -> item list Lwt.t)]
  in
  ignore
    [%client
      ( let choose item = Lwt.async (fun () -> choose ~%follow ~%input item) in
        Eliom.Lib.Dom_reference.retain
          (To_dom.of_element ~%widget)
          ~keep:(React.E.map choose (React.S.changes ~%item));
        if ~%focus
        then Eliom.Client.onload (fun () -> (To_dom.of_input ~%input)##focus)
        : unit
      )];
  F.div
    ~a:[F.a_class ["ocsimap-suggestions"]]
    [ widget
    ; F.p
        ~a:[F.a_class ["ocsimap-search-failure"]; F.a_role ["alert"]]
        [F.txt [%i18n S.request_failed]]
    ]
