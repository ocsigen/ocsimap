open%shared Ocsimap_domain
module%client RList = ReactiveData.RList

type%shared t =
  { place : Place.t
  ; rating : Rating.summary option Eliom.Shared.React.S.t
  ; mine : Review.t option Eliom.Shared.React.S.t
  ; reviews : Review.t Eliom.Shared.ReactiveData.RList.t
  ; photos : Photo.t list Eliom.Shared.React.S.t
  ; append : (Review.t list -> unit) Eliom.Client_value.t
  ; receive : (Review.news -> unit) Eliom.Client_value.t
  ; change_mine : (Review.t option -> unit) Eliom.Client_value.t
  }

let%client position reviews id =
  List.find_index
    (fun {Review.id = other; _} -> Int64.equal id other)
    (RList.value reviews)

(* Those published in the meantime have shifted the next ones. *)
let%client append reviews handle next =
  let add ({Review.id; _} as review) =
    if Option.is_none (position reviews id) then RList.snoc review handle
  in
  List.iter add next

let%client remove reviews handle id =
  Option.iter (fun i -> RList.remove i handle) (position reviews id)

let%client is_mine mine id =
  match React.S.value mine with
  | Some {Review.id = other; _} -> Int64.equal id other
  | None -> false

let%client receive reviews handle mine set_mine = function
  | Review.Published review ->
      remove reviews handle review.id;
      RList.cons review handle;
      if is_mine mine review.id then set_mine (Some review)
  | Deleted id ->
      remove reviews handle id;
      if is_mine mine id then set_mine None

(* The marker of the place, as long as its page is there *)
let%client follow_rating place rating =
  let show rating =
    Map_engine.set_markers
      [Marker.view (Marker.selected_place {place with Place.rating})]
  in
  let ratings = Lwt_react.E.to_stream (React.S.changes rating) in
  Eliom.Client.Page_status.while_active (fun () -> Lwt_stream.iter show ratings)

let%shared make place {Reviews.last; mine; photos; _} =
  let rating, set_rating = Eliom.Shared.React.S.create place.Place.rating in
  let mine, set_mine = Eliom.Shared.React.S.create mine in
  let photos, set_photos = Eliom.Shared.React.S.create photos in
  let reviews, handle = Eliom.Shared.ReactiveData.RList.create last in
  let receive =
    [%client
      ( fun {Review.summary; photos; change} ->
          ~%set_rating summary;
          ~%set_photos photos;
          receive ~%reviews ~%handle ~%mine ~%set_mine change
        : Review.news -> unit
      )]
  in
  ignore
    [%client
      ( Review_news.follow ~%place.Place.id ~%receive;
        follow_rating ~%place ~%rating
        : unit
      )];
  { place
  ; rating
  ; mine
  ; reviews
  ; photos
  ; append = [%client (append ~%reviews ~%handle : Review.t list -> unit)]
  ; receive
  ; change_mine =
      [%client (fun mine -> ~%set_mine mine : Review.t option -> unit)]
  }

let%client load_more {place; reviews; append; _} =
  let%lwt next = Reviews.find place.id (List.length (RList.value reviews)) in
  append next;
  Lwt.return (not (List.is_empty next))

let%client change {receive; change_mine; _} ({Review.change; _} as news) =
  ( match change with
  | Published review -> change_mine (Some review)
  | Deleted _ -> ()
  );
  receive news

let%client publish ({place; _} as reviews) opinion ~kept_photos =
  match%lwt Reviews.publish place.id opinion kept_photos with
  | Accepted news -> change reviews news; Lwt.return_ok ()
  | Refused refusal -> Lwt.return_error refusal

let%client delete ({place; _} as reviews) =
  let%lwt news = Reviews.delete place.id in
  Option.iter (change reviews) news;
  Lwt.return_unit

let%client add_photo ({place; _} as reviews) file =
  let%lwt news = Reviews.add_photo place.id file in
  Option.iter (change reviews) news;
  Lwt.return (Option.is_some news)
