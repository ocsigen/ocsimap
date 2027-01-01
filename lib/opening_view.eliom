open%shared Ocsimap_domain
open%shared Eliom.Content.Html.F

let%server weekday date =
  match CalendarLib.Date.day_of_week date with
  | Mon -> Weekday.Monday
  | Tue -> Tuesday
  | Wed -> Wednesday
  | Thu -> Thursday
  | Fri -> Friday
  | Sat -> Saturday
  | Sun -> Sunday

let%server now () =
  let now = Os.Date.now ~timezone:Region.timezone () in
  { Opening.day = weekday (Os.Date.to_local_date now)
  ; time = Local_clock.of_date now
  }

let%shared view_status status =
  let opened detail =
    [strong ~a:[a_class ["ocsimap-open"]] [%i18n open_now]; txt (" · " ^ detail)]
  in
  let closed detail =
    strong ~a:[a_class ["ocsimap-closed"]] [%i18n closed_now]
    :: List.map (fun detail -> txt (" · " ^ detail)) (Option.to_list detail)
  in
  span
    ( match status with
    | Opening.Always_open -> opened [%i18n S.day_and_night]
    | Open {closes} -> opened [%i18n S.closes_at ~time:(Notation.clock closes)]
    | Closed None -> closed None
    | Closed (Some (Today time)) ->
        closed (Some [%i18n S.opens_at ~time:(Notation.clock time)])
    | Closed (Some (On (day, time))) ->
        let day = Notation.weekday_in_sentence day in
        closed (Some [%i18n S.opens_on ~day ~time:(Notation.clock time)])
    )

let%shared hours = function
  | [] -> [%i18n closed_now]
  | ranges ->
      let range {Opening.opens; closes} =
        Notation.clock opens ^ " – " ^ Notation.clock closes
      in
      [txt (String.concat ", " (List.map range ranges))]

let%shared row (day, ranges) =
  tr [th ~a:[a_scope `Row] [txt (Notation.weekday day)]; td (hours ranges)]

let%shared make ~now = function
  | Place.As_written hours -> txt hours
  | Known (Always as opening) -> view_status (Opening.status opening now)
  | Known (Weekly week as opening) ->
      details
        (summary [view_status (Opening.status opening now)])
        [table (List.map row week)]
