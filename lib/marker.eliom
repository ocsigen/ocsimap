open%shared Ocsimap_domain
open%shared Eliom.Content.Html

type%shared shape =
  | Milestone of {colour : Colour.t; icon : Icon.t; number : string option}
  | Dot

type%shared label = Shown of string | Spoken of string
type%shared emphasis = Ordinary | Selected

type%shared t =
  { position : Lonlat.t
  ; shape : shape
  ; label : label
  ; emphasis : emphasis
  ; page : Osm_id.t option
  ; row : Html_types.li D.elt option
  }

let%shared milestone
    ?number ?(emphasis = Ordinary) ?page ?row ~label colour icon position =
  { position
  ; shape = Milestone {colour; icon; number}
  ; label
  ; emphasis
  ; page
  ; row
  }

let%shared of_place
    ?emphasis ?page ?row ~label {Place.category; rating; position; _} =
  let number =
    Option.map (fun {Rating.average; _} -> Notation.decimal average) rating
  in
  milestone ?number ?emphasis ?page ?row ~label (Family category)
    (Icon.of_category category)
    position

let%shared place ?row ({Place.id; name; rating; _} as place) =
  let rating = Option.map Rating_view.spoken rating in
  let label = Spoken (String.concat ", " (name :: Option.to_list rating)) in
  of_place place ?row ~label ~page:id

let%shared saved_place {Saved_list.symbol; tint; _} {Place.id; name; position; _}
    =
  milestone ~label:(Spoken name) ~page:id (User tint) (Icon.of_symbol symbol)
    position

let%shared user_address {User_address.kind; position; _} =
  milestone
    ~label:(Shown (Notation.address_kind kind))
    Brand
    (Icon.of_address_kind kind)
    position

let%shared selected_place ({Place.name; _} as place) =
  of_place place ~label:(Shown name) ~emphasis:Selected

let%shared origin stop position =
  { position
  ; shape = Dot
  ; label = Spoken (Stop_view.name stop)
  ; emphasis = Ordinary
  ; page = None
  ; row = None
  }

let%shared destination stop position =
  let colour =
    match stop with
    | Stop.Place {category; _} -> Colour.Family category
    | Point _ | Mine _ | Here -> Brand
  in
  milestone
    ~label:(Shown (Stop_view.name stop))
    colour (Stop_view.icon stop) position

let%shared ends ~origin:start ~destination:end_ (from, to_) =
  List.filter_map Fun.id
    [Option.map (origin start) from; Option.map (destination end_) to_]

let%shared route colour mode {Proposal.merit; route; milestone = position} =
  let duration = Notation.duration route.duration in
  let label = Spoken (String.concat ", " [duration; Notation.merit merit]) in
  Option.map
    (milestone ~number:duration ~label colour (Icon.of_travel_mode mode))
    position

let%shared drawing {shape; _} =
  match shape with
  | Milestone {colour; icon; number} -> Milestone.view ?number colour icon
  | Dot -> F.span ~a:[F.a_class ["ocsimap-marker-dot"]] []

let%client label_view = function
  | Shown text -> F.span ~a:[F.a_class ["ocsimap-marker-label"]] [F.txt text]
  | Spoken text -> Hidden.text text

(* The mouse over one of them points at the other. *)
let%client point_together a b =
  let point_from element other =
    Manip.Ev.onmouseover element (fun _ ->
        Manip.Class.add other "ocsimap-pointed";
        true
    );
    Manip.Ev.onmouseout element (fun _ ->
        Manip.Class.remove other "ocsimap-pointed";
        true
    )
  in
  point_from a b; point_from b a

let%client view ({position; label; emphasis; page; row; _} as marker) =
  let contents = [drawing marker; label_view label] in
  let classes =
    match emphasis with
    | Ordinary -> ["ocsimap-marker"]
    | Selected -> ["ocsimap-marker"; "ocsimap-marker-selected"]
  in
  let element =
    match page with
    | None -> D.div ~a:[D.a_class classes] contents
    | Some id ->
        D.div
          ~a:[D.a_class classes]
          [Link.make contents (Link.to_ Place_services.place_service id)]
  in
  Option.iter (point_together element) row;
  position, element
