open%shared Ocsimap_domain
open%shared Eliom.Content.Html

let%shared uri file =
  F.make_uri ~service:(Eliom.Service.static_dir ()) ["photos"; file]

let%shared make {Photo.file; author} =
  let alt = [%i18n S.photo_by ~name:(Person.full_name author)] in
  F.img ~src:(uri file) ~alt ~a:[F.a_loading `Lazy] ()
