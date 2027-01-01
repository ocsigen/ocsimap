type range = {opens : Clock.t; closes : Clock.t} [@@deriving json]
type hours = range list [@@deriving json]
type t = Always | Weekly of (Weekday.t * hours) list [@@deriving json]

(* All the elements, or nothing if one is missing. *)
let all options =
  List.fold_right
    (fun option rest ->
      Option.bind option (fun x -> Option.map (List.cons x) rest)
    )
    options (Some [])

let split separator string =
  List.map String.trim (String.split_on_char separator string)

let clock string =
  match List.map int_of_string_opt (split ':' string) with
  | [Some 24; Some 0] -> Clock.make 0 0
  | [Some hour; Some minute] ->
      Clock.make (if hour > 24 then hour - 24 else hour) minute
  | _ -> None

let range string =
  match List.map clock (split '-' string) with
  | [Some opens; Some closes] -> Some {opens; closes}
  | _ -> None

let hours = function
  | "off" | "closed" -> Some []
  | string -> all (List.map range (split ',' string))

let day = function
  | "Mo" -> Some Weekday.Monday
  | "Tu" -> Some Tuesday
  | "We" -> Some Wednesday
  | "Th" -> Some Thursday
  | "Fr" -> Some Friday
  | "Sa" -> Some Saturday
  | "Su" -> Some Sunday
  | _ -> None

let rec until last = function
  | [] -> []
  | day :: _ when day = last -> [day]
  | day :: days -> day :: until last days

let months =
  [ "Jan"
  ; "Feb"
  ; "Mar"
  ; "Apr"
  ; "May"
  ; "Jun"
  ; "Jul"
  ; "Aug"
  ; "Sep"
  ; "Oct"
  ; "Nov"
  ; "Dec"
  ]

(* "Dec25" *)
let is_date string =
  String.length string > 3
  && List.mem (String.sub string 0 3) months
  && int_of_string_opt (String.sub string 3 (String.length string - 3)) <> None

let days string =
  match string, List.map day (split '-' string) with
  | ("PH" | "SH"), _ -> Some []
  | _ when is_date string -> Some []
  | _, [Some day] -> Some [day]
  | _, [Some first; Some last] -> Some (until last (Weekday.from first))
  | _ -> None

(* The days of a rule come before its hours: "Mo, We 10:00-12:00, 14:00-18:00".
   What follows its hours is not understood. *)
let rule string =
  let words = List.filter (( <> ) "") (String.split_on_char ' ' string) in
  let is_day word = word.[0] < '0' || word.[0] > '9' in
  let selector, hours_words =
    match List.rev words with
    | (("off" | "closed") as off) :: selector -> List.rev selector, [off]
    | _ -> List.take_while is_day words, List.drop_while is_day words
  in
  let selector = String.concat "" selector in
  let hours = hours (String.concat "" hours_words) in
  let days =
    match selector with
    | "" -> Some Weekday.all
    | _ -> Option.map List.concat (all (List.map days (split ',' selector)))
  in
  match days, hours with
  | Some days, Some hours -> Some (days, hours)
  | _ -> None

(* A rule replaces the previous ones for its days. *)
let week rules =
  let hours_of day =
    List.fold_left
      (fun hours (days, new_hours) ->
        if List.mem day days then new_hours else hours
      )
      [] rules
  in
  let by_opening a b = Clock.compare a.opens b.opens in
  List.map (fun day -> day, List.sort by_opening (hours_of day)) Weekday.all

let is_midnight clock = Clock.compare clock (Clock.of_minutes 0) = 0
let is_whole_day {opens; closes} = is_midnight opens && is_midnight closes

let of_string string =
  match String.trim string with
  | "24/7" -> Some Always
  | string ->
      let rules = List.filter (( <> ) "") (split ';' string) in
      Option.bind
        (all (List.map rule rules))
        (fun rules ->
          let week = week rules in
          let every_day f = List.for_all (fun (_, hours) -> f hours) week in
          if every_day List.is_empty
          then None
          else if every_day (List.exists is_whole_day)
          then Some Always
          else Some (Weekly week)
        )

type moment = {day : Weekday.t; time : Clock.t} [@@deriving json]
type next_opening = Today of Clock.t | On of Weekday.t * Clock.t

type status =
  | Always_open
  | Open of {closes : Clock.t}
  | Closed of next_opening option

let is_overnight {opens; closes} = Clock.compare closes opens <= 0

(* At midnight, a place can go on with the hours of the next day. *)
let rec closing_time week day {closes; _} =
  let tomorrow = Weekday.next day in
  let goes_on {opens; _} = is_midnight closes && is_midnight opens in
  match List.find_opt goes_on (List.assoc tomorrow week) with
  | Some range -> closing_time week tomorrow range
  | None -> closes

let status opening {day = today; time = now} =
  match opening with
  | Always -> Always_open
  | Weekly week -> (
      let hours day = List.assoc day week in
      let following = List.filter (( <> ) today) (Weekday.from today) in
      let since_yesterday range =
        is_overnight range && Clock.compare now range.closes < 0
      in
      let since_today range =
        Clock.compare range.opens now <= 0
        && (is_overnight range || Clock.compare now range.closes < 0)
      in
      match
        ( List.find_opt since_yesterday (hours (Weekday.previous today))
        , List.find_opt since_today (hours today) )
      with
      | Some {closes; _}, _ -> Open {closes}
      | None, Some range -> Open {closes = closing_time week today range}
      | None, None -> (
          let later {opens; _} = Clock.compare opens now > 0 in
          let first day =
            match hours day with
            | [] -> None
            | {opens; _} :: _ -> Some (On (day, opens))
          in
          match List.find_opt later (hours today) with
          | Some {opens; _} -> Closed (Some (Today opens))
          | None -> Closed (List.find_map first (following @ [today]))
        )
    )
