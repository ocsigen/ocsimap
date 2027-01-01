let%shared of_date date =
  let time = Os.Date.to_local_time date in
  Ocsimap_domain.Clock.of_minutes
    ((60 * CalendarLib.Time.hour time) + CalendarLib.Time.minute time)
