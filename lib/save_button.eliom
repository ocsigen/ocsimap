open%shared Ocsimap_domain
open%shared Eliom.Content.Html

type%shared state = {containing : Saved_list.id list; is_wanted : bool}
[@@deriving json]

let%rpc get_state myid_o (spot : Spot.t) : state Lwt.t =
  match myid_o with
  | None -> Lwt.return {containing = []; is_wanted = false}
  | Some myid ->
      let%lwt containing = Saved_list_db.containing myid spot in
      let is_wanted = Wanted_action.is_wanted (Save spot) in
      Lwt.return {containing; is_wanted}

let%client remove id = List.filter (fun other -> not (Int64.equal id other))
let%client add id ids = id :: remove id ids

(* Shows the change at once, and undoes it if it fails. *)
let%client save_or_not spot id update is_saved () =
  let save, change, undo =
    if is_saved
    then Saved_lists.remove, remove, add
    else Saved_lists.add, add, remove
  in
  update (change id);
  try%lwt save id spot
  with e ->
    update (undo id);
    Lwt.reraise e

let%client list_choice
    spot containing update {Saved_list.id; look = {name; symbol; tint}; _} =
  let is_saved = React.S.map (List.exists (Int64.equal id)) containing in
  let save_or_not _ =
    Error_report.async (save_or_not spot id update (React.S.value is_saved))
  in
  F.li
    [ F.label
        ~a:[F.a_class ["ocsimap-row"]]
        [ F.span [Milestone.view (User tint) (Icon.of_symbol symbol)]
        ; F.strong [F.txt name]
        ; F.Raw.input
            ~a:
              [ F.a_input_type `Checkbox
              ; R.filter_attrib (F.a_checked ()) is_saved
              ; F.a_onchange save_or_not
              ]
            ()
        ]
    ]

let%client choose_lists spot containing update =
  let%lwt lists = Saved_lists.get () in
  let save_in_new_list close () =
    let%lwt () = close () in
    List_form.create (fun id ->
        let%lwt () = Saved_lists.add id spot in
        update (add id);
        Lwt.return_unit
    )
  in
  Popup.show ~onclose:Wanted_action.forget ~title:[%i18n S.save_in]
    (fun close ->
      [ F.ul (List.map (list_choice spot containing update) lists)
      ; Control.button ~icon:Plus [%i18n S.new_list]
          ~a:[F.a_onclick (fun _ -> Error_report.async (save_in_new_list close))]
      ]
  )

let%client save spot containing update () =
  match Os.Current_user.Opt.get_current_userid () with
  | None ->
      Wanted_action.sign_in ~action:(Save spot) ~title:[%i18n S.save]
        [%i18n S.sign_in_to_save]
  | Some _ -> choose_lists spot containing update

let%shared make spot {containing; is_wanted} =
  let containing, set_containing = Eliom.Shared.React.S.create containing in
  let save =
    [%client
      ( fun () ->
          let update f = ~%set_containing (f (React.S.value ~%containing)) in
          Error_report.async (save ~%spot ~%containing update)
        : unit -> unit
      )]
  in
  if is_wanted then ignore [%client (Eliom.Client.onload ~%save : unit)];
  let is_saved =
    Eliom.Shared.React.S.map
      [%shared function [] -> false | _ :: _ -> true]
      containing
  in
  let text =
    Eliom.Shared.React.S.map
      [%shared
        fun is_saved -> if is_saved then [%i18n S.saved] else [%i18n S.save]]
      is_saved
  in
  ( Control.button_with ~icon:Bookmark (R.txt text)
      ~a:[F.a_onclick [%client fun _ -> ~%save ()]]
  , is_saved )
