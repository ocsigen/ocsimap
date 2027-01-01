open%server Ocsimap_domain

let%rpc my_addresses myid_o () : User_address.t list Lwt.t =
  match myid_o with
  | None -> Lwt.return_nil
  | Some myid -> User_address_db.of_user myid

let%rpc find (endpoint : Endpoint.t) : Stop.t option Lwt.t =
  match endpoint with
  | Here -> Lwt.return_some Stop.Here
  | Place id ->
      let%lwt place = Place_db.find id in
      Lwt.return (Option.map (fun (place, _) -> Stop.Place place) place)
  | Point position ->
      let%lwt address = Place_db.address_at position in
      Lwt.return_some (Stop.Point {position; address})
  | Mine kind ->
      let%lwt addresses = my_addresses () in
      Lwt.return
        (Option.map
           (fun address -> Stop.Mine address)
           (User_address.find kind addresses)
        )

let%server address = function
  | Stop.Place {name; address; position; _} ->
      Some (String.concat ", " (name :: Option.to_list address), position)
  | Point {address; position} ->
      Some (Option.value address ~default:(Lonlat.to_string position), position)
  | Mine {address; position; _} -> Some (address, position)
  | Here -> None

let%rpc set_my_address myid (kind : User_address.kind) (endpoint : Endpoint.t) :
    unit Lwt.t =
  let%lwt stop = find endpoint in
  match Option.bind stop address with
  | None -> Lwt.fail Not_found
  | Some (address, position) ->
      User_address_db.set myid {kind; address; position}

let%rpc delete_my_address myid (kind : User_address.kind) : unit Lwt.t =
  User_address_db.delete myid kind
