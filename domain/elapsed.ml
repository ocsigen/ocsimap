type t = Today | Days of int | Weeks of int | Months of int | Years of int
[@@deriving json]

let of_days days =
  match days with
  | days when days <= 0 -> Today
  | days when days < 7 -> Days days
  | days when days < 30 -> Weeks (days / 7)
  | days when days < 365 -> Months (days / 30)
  | days -> Years (days / 365)
