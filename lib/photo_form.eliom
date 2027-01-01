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

type%client photo =
  {name : string; image : Html_types.flow5 elt; source : source}

let%client alt name = [%i18n S.photo_named ~name]

let%client published rank file =
  let name = string_of_int (rank + 1) in
  let image = D.img ~src:(Photo_view.uri file) ~alt:(alt name) () in
  {name; image; source = Published file}

let%client make files =
  let photos, handle = RList.create (List.mapi published files) in
  let remove photo =
    Option.iter
      (fun position -> RList.remove position handle)
      (List.find_index (( == ) photo) (RList.value photos))
  in
  let item ({name; image; _} as photo) =
    F.li
      [ image
      ; Control.icon_button Close [%i18n S.remove_photo ~name]
          ~a:[F.a_onclick (fun _ -> remove photo)]
      ]
  in
  let add_one file =
    let name = Js.to_string file##.name in
    let image, is_readable = Photo_view.chosen ~alt:(alt name) file in
    let photo = {name; image; source = Chosen file} in
    RList.snoc photo handle;
    let%lwt is_readable = is_readable in
    if not is_readable
    then (
      remove photo;
      Os.Msg.msg ~level:`Err [%i18n S.photo_unreadable]
    );
    Lwt.return_unit
  in
  let add files =
    let room = Review.most_photos - List.length (RList.value photos) in
    List.iter
      (fun file -> Error_report.async (fun () -> add_one file))
      (List.take room files);
    if List.length files > room
    then Os.Msg.msg ~level:`Err [%i18n S.most_photos ~n:Review.most_photos]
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
