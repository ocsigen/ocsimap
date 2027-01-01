type t = Monday | Tuesday | Wednesday | Thursday | Friday | Saturday | Sunday
[@@deriving json]

let all = [Monday; Tuesday; Wednesday; Thursday; Friday; Saturday; Sunday]

let from day =
  let is_other = ( <> ) day in
  List.drop_while is_other all @ List.take_while is_other all

let next = function
  | Monday -> Tuesday
  | Tuesday -> Wednesday
  | Wednesday -> Thursday
  | Thursday -> Friday
  | Friday -> Saturday
  | Saturday -> Sunday
  | Sunday -> Monday

let previous = function
  | Monday -> Sunday
  | Tuesday -> Monday
  | Wednesday -> Tuesday
  | Thursday -> Wednesday
  | Friday -> Thursday
  | Saturday -> Friday
  | Sunday -> Saturday
