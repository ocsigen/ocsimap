open Ocsimap_domain

let test_header () =
  let check name expected header =
    Alcotest.(check bool) name true (Picture_format.of_header header = expected)
  in
  check "JPEG" (Some Jpeg) "\xFF\xD8\xFF\xE0\x00\x10JFIF\x00\x01";
  check "PNG" (Some Png) "\x89PNG\r\n\x1A\n\x00\x00\x00\x0D";
  check "WebP" (Some Webp) "RIFF\x10\x00\x00\x00WEBP";
  check "sound" None "RIFF\x10\x00\x00\x00WAVE";
  check "SVG" None "<svg xmlns=\"";
  check "empty" None ""

let suite = "Picture format", [Alcotest.test_case "header" `Quick test_header]
