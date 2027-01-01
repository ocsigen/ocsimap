open%shared Ocsimap_domain

let%shared decimal x =
  let text = Printf.sprintf "%.1f" x in
  match Ocsimap_i18n.get_language () with
  | En -> text
  | Fr -> String.map (function '.' -> ',' | c -> c) text

let%shared distance distance =
  match Distance.round distance with
  | Metres metres -> Printf.sprintf "%d\u{a0}m" metres
  | Kilometres kilometres when Float.is_integer kilometres ->
      Printf.sprintf "%.0f\u{a0}km" kilometres
  | Kilometres kilometres -> decimal kilometres ^ "\u{a0}km"

let%shared rough_position {Location.margin; _} =
  [%i18n S.rough_position ~distance:(distance margin)]

let%shared clock {Clock.hour; minute} =
  match Ocsimap_i18n.get_language () with
  | En -> Printf.sprintf "%d:%02d" hour minute
  | Fr when minute = 0 -> Printf.sprintf "%d\u{a0}h" hour
  | Fr -> Printf.sprintf "%d\u{a0}h\u{a0}%02d" hour minute

let%shared category ?many = function
  | Category.Restaurant -> [%i18n S.category_restaurant ?many]
  | Cafe -> [%i18n S.category_cafe ?many]
  | Bakery -> [%i18n S.category_bakery ?many]
  | Pharmacy -> [%i18n S.category_pharmacy ?many]
  | Museum -> [%i18n S.category_museum ?many]
  | Park -> [%i18n S.category_park ?many]
  | Hotel -> [%i18n S.category_hotel ?many]
  | Station -> [%i18n S.category_station ?many]

let%shared suggestion_kind = function
  | Suggestion.Place (_, place) -> category place
  | Street -> [%i18n S.kind_street]
  | Address -> [%i18n S.kind_address]
  | Town -> [%i18n S.kind_town]

let%shared weekday = function
  | Weekday.Monday -> [%i18n S.monday]
  | Tuesday -> [%i18n S.tuesday]
  | Wednesday -> [%i18n S.wednesday]
  | Thursday -> [%i18n S.thursday]
  | Friday -> [%i18n S.friday]
  | Saturday -> [%i18n S.saturday]
  | Sunday -> [%i18n S.sunday]

let%shared wheelchair = function
  | Wheelchair.Accessible -> [%i18n S.wheelchair_accessible]
  | Limited -> [%i18n S.wheelchair_limited]
  | Not_accessible -> [%i18n S.wheelchair_not_accessible]

let%shared weekday_in_sentence day =
  match Ocsimap_i18n.get_language () with
  | En -> weekday day
  | Fr -> String.uncapitalize_ascii (weekday day)

let%shared is_many n =
  match Ocsimap_i18n.get_language () with En -> n <> 1 | Fr -> n > 1

let%shared duration duration =
  match Duration.to_minutes duration with
  | minutes when minutes < 60 -> Printf.sprintf "%d\u{a0}min" minutes
  | minutes ->
      Printf.sprintf "%d\u{a0}h\u{a0}%02d" (minutes / 60) (minutes mod 60)

let%shared elapsed = function
  | Elapsed.Today -> [%i18n S.today]
  | Days 1 -> [%i18n S.yesterday]
  | Days n -> [%i18n S.days_ago ~n]
  | Weeks n -> [%i18n S.weeks_ago ~n ~many:(is_many n)]
  | Months n -> [%i18n S.months_ago ~n ~many:(is_many n)]
  | Years n -> [%i18n S.years_ago ~n ~many:(is_many n)]

let%shared rating rating =
  let n = Rating.to_int rating in
  [%i18n S.stars ~n ~many:(is_many n)]

let%shared travel_mode = function
  | Travel_mode.Walking -> [%i18n S.walking]
  | Cycling -> [%i18n S.cycling]
  | Driving -> [%i18n S.driving]

let%shared cycling_style = function
  | Route_profile.Fast -> [%i18n S.cycling_fast]
  | Balanced -> [%i18n S.cycling_balanced]
  | Quiet -> [%i18n S.cycling_quiet]

let%shared merit = function
  | Proposal.Recommended -> [%i18n S.route_recommended]
  | Shortest -> [%i18n S.route_shortest]
  | Other -> [%i18n S.route_other]

let%shared symbol = function
  | Saved_list.Heart -> [%i18n S.symbol_heart]
  | Flag -> [%i18n S.symbol_flag]
  | Star -> [%i18n S.symbol_star]
  | Coffee -> [%i18n S.symbol_coffee]
  | Trees -> [%i18n S.symbol_trees]
  | Bicycle -> [%i18n S.symbol_bicycle]

let%shared tint = function
  | Tint.Blue -> [%i18n S.blue]
  | Orange -> [%i18n S.orange]
  | Green -> [%i18n S.green]
  | Violet -> [%i18n S.violet]
  | Pink -> [%i18n S.pink]

let%shared address_kind = function
  | User_address.Home -> [%i18n S.home]
  | Work -> [%i18n S.work]

let%shared report_reason = function
  | Report.Offensive -> [%i18n S.offensive]
  | Advertising -> [%i18n S.advertising]
  | Personal_data -> [%i18n S.personal_data]
  | Off_topic -> [%i18n S.off_topic]

let%shared theme = function
  | Preferences.System -> [%i18n S.theme_of_system]
  | Light -> [%i18n S.light]
  | Dark -> [%i18n S.dark]
