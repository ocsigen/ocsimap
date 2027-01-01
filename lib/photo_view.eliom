open%shared Ocsimap_domain
open%shared Eliom.Content.Html
open%client Js_of_ocaml
open%client Js_of_ocaml_lwt

let%shared uri file =
  F.make_uri ~service:(Eliom.Service.static_dir ()) ["photos"; file]

let%shared make {Photo.file; author} =
  let alt = [%i18n S.photo_by ~name:(Person.full_name author)] in
  F.img ~src:(uri file) ~alt ~a:[F.a_loading `Lazy] ()

let%client is_loaded image =
  Lwt.pick
    [ Lwt.map (fun _ -> true) (Lwt_js_events.load image)
    ; Lwt.map (fun _ -> false) (Lwt_js_events.error image)
    ]

let%client chosen ~alt file =
  let urls = Dom_html.window##._URL in
  let url = urls##createObjectURL file in
  let image = D.img ~src:(Js.to_string url) ~alt () in
  let is_readable =
    let%lwt is_loaded = is_loaded (To_dom.of_img image) in
    urls##revokeObjectURL url;
    Lwt.return is_loaded
  in
  image, is_readable
