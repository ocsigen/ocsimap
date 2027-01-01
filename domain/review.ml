type opinion = {rating : Rating.t; text : string option} [@@deriving json]

let longest_text = 2000

let check ({text; _} as opinion) =
  match String.trim (Option.value text ~default:"") with
  | "" -> Some {opinion with text = None}
  | text when Characters.count text > longest_text -> None
  | text -> Some {opinion with text = Some text}

type id = int64 [@@deriving json]

type t =
  { id : id
  ; author : Person.t
  ; age : Elapsed.t
  ; opinion : opinion
  ; photos : string list
  }
[@@deriving json]

let most_photos = 4

type change = Published of t | Deleted of id [@@deriving json]

type news =
  {change : change; summary : Rating.summary option; photos : Photo.t list}
[@@deriving json]

type refusal = Text_too_long | Name_missing | Too_many_today [@@deriving json]
type answer = Accepted of news | Refused of refusal [@@deriving json]
