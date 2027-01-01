type t = Jpeg | Png | Webp

let all = [Jpeg; Png; Webp]
let name = function Jpeg -> "jpeg" | Png -> "png" | Webp -> "webp"
let media_type format = "image/" ^ name format
let header_length = 12

let of_header header =
  let starts_with prefix = String.starts_with header ~prefix in
  if starts_with "\xFF\xD8\xFF"
  then Some Jpeg
  else if starts_with "\x89PNG\r\n\x1A\n"
  then Some Png
  else if starts_with "RIFF" && String.ends_with header ~suffix:"WEBP"
  then Some Webp
  else None
