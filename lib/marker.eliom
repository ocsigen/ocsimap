open%shared Ocsimap_domain
open%shared Eliom.Content.Html

type%shared shape =
  | Milestone of {colour : Colour.t; icon : Icon.t; number : string option}
  | Dot
  | Device

type%shared label = Shown of string | Spoken of string
type%shared emphasis = Ordinary | Selected

type%shared t =
  { position : Lonlat.t
  ; shape : shape
  ; label : label
  ; emphasis : emphasis
  ; page : Spot.t option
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
  of_place place ?row ~label ~page:(Place id)

let%shared point ?row ({Point.position; _} as point) =
  milestone ?row
    ~label:(Spoken (Point.title point))
    ~page:(Point position) Brand Map_pin position

let%shared saved {Saved_list.symbol; tint; _} item =
  let (Saved_list.Place {position; _} | Point {position; _}) = item in
  milestone
    ~label:(Spoken (Saved_list.title item))
    ~page:(Saved_list.spot item) (User tint) (Icon.of_symbol symbol) position

let%shared user_address {User_address.kind; position; _} =
  milestone
    ~label:(Shown (Notation.address_kind kind))
    Brand
    (Icon.of_address_kind kind)
    position

let%shared selected_place ({Place.name; _} as place) =
  of_place place ~label:(Shown name) ~emphasis:Selected

let%shared selected_point ({Point.position; _} as point) =
  let label =
    match Point.known_name point with
    | Some name -> Shown name
    | None -> Spoken [%i18n S.marker]
  in
  milestone ~label ~emphasis:Selected Brand Map_pin position

let%shared flat shape name position =
  { position
  ; shape
  ; label = Spoken name
  ; emphasis = Ordinary
  ; page = None
  ; row = None
  }

let%shared origin stop = flat Dot (Stop_view.name stop)
let%shared device position = flat Device [%i18n S.my_position] position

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
  | Device -> F.span ~a:[F.a_class ["ocsimap-marker-device"]] []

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

let%client page_link = function
  | Spot.Place id -> Link.to_ Place_services.place_service id
  | Point position -> Link.to_ Place_services.point_service position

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
    | Some spot ->
        D.div ~a:[D.a_class classes] [Link.make contents (page_link spot)]
  in
  Option.iter (point_together element) row;
  position, element
