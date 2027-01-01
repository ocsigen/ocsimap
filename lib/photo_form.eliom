open%client Ocsimap_domain
open%client Eliom.Content.Html
open%client Js_of_ocaml
module%client RList = ReactiveData.RList

type%client t =
  { contents : Html_types.div elt
  ; kept : unit -> string list
  ; chosen : unit -> File.file Js.t list
  }

type%client source = Published of string | Chosen of File.file Js.t
type%client photo = {name : string; source : source}

let%client published rank file =
  {name = string_of_int (rank + 1); source = Published file}

let%client chosen file = {name = Js.to_string file##.name; source = Chosen file}

let%client image {name; source} =
  let alt = [%i18n S.photo_named ~name] in
  match source with
  | Published file -> F.img ~src:(Photo_view.uri file) ~alt ()
  | Chosen file ->
      let urls = Dom_html.window##._URL in
      let url = urls##createObjectURL file in
      let revoke _ = urls##revokeObjectURL url in
      F.img ~src:(Js.to_string url) ~alt
        ~a:[F.a_onload revoke; F.a_onerror revoke]
        ()

let%client make files =
  let photos, handle = RList.create (List.mapi published files) in
  let remove photo =
    Option.iter
      (fun position -> RList.remove position handle)
      (List.find_index (( == ) photo) (RList.value photos))
  in
  let item ({name; _} as photo) =
    F.li
      [ image photo
      ; Control.icon_button Close [%i18n S.remove_photo ~name]
          ~a:[F.a_onclick (fun _ -> remove photo)]
      ]
  in
  let add files =
    let room = Review.most_photos - List.length (RList.value photos) in
    List.iter
      (fun file -> RList.snoc (chosen file) handle)
      (List.take room files)
  in
  let is_full =
    React.S.map
      (fun photos -> List.length photos >= Review.most_photos)
      (RList.signal photos)
  in
  let media_type format = "image/" ^ Picture_format.name format in
  let chooser =
    Control.file_chooser ~icon:Camera [%i18n S.add_photos]
      ~a:[R.filter_attrib (F.a_class ["ocsimap-absent"]) is_full]
      ~accept:(List.map media_type Picture_format.all)
      add
  in
  let files select () =
    List.filter_map (fun {source; _} -> select source) (RList.value photos)
  in
  { contents =
      F.div
        ~a:[F.a_class ["ocsimap-photo-form"]]
        [R.ul (RList.map item photos); chooser]
  ; kept = files (function Published file -> Some file | Chosen _ -> None)
  ; chosen = files (function Chosen file -> Some file | Published _ -> None)
  }
