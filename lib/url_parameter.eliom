open%shared Ocsimap_domain

let%shared decode of_string string =
  match of_string string with Some value -> value | None -> invalid_arg string

let%client codec of_string to_string =
  {Eliom.Parameter.of_string = decode of_string; to_string}

let%shared string_of_camera = function
  | Some camera -> Camera.to_string camera
  | None -> ""

let%server camera =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( {of_string = Camera.of_string; to_string = string_of_camera}
          : Camera.t option Eliom.Parameter.to_and_of
        )]
    ~of_string:Camera.of_string ~to_string:string_of_camera

let%server position =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( codec Lonlat.of_string Lonlat.to_string
          : Lonlat.t Eliom.Parameter.to_and_of
        )]
    ~of_string:(decode Lonlat.of_string) ~to_string:Lonlat.to_string

let%server osm_id =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( codec Osm_id.of_string Osm_id.to_string
          : Osm_id.t Eliom.Parameter.to_and_of
        )]
    ~of_string:(decode Osm_id.of_string) ~to_string:Osm_id.to_string

let%server category =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( codec Category.of_string Category.to_string
          : Category.t Eliom.Parameter.to_and_of
        )]
    ~of_string:(decode Category.of_string)
    ~to_string:Category.to_string

let%server endpoint =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( codec Endpoint.of_string Endpoint.to_string
          : Endpoint.t Eliom.Parameter.to_and_of
        )]
    ~of_string:(decode Endpoint.of_string)
    ~to_string:Endpoint.to_string

let%server route_profile =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( codec Route_profile.of_string Route_profile.to_string
          : Route_profile.t Eliom.Parameter.to_and_of
        )]
    ~of_string:(decode Route_profile.of_string)
    ~to_string:Route_profile.to_string

let%server address_kind =
  Eliom.Parameter.user_type
    ~client_to_and_of:
      [%client
        ( codec User_address.kind_of_string User_address.string_of_kind
          : User_address.kind Eliom.Parameter.to_and_of
        )]
    ~of_string:(decode User_address.kind_of_string)
    ~to_string:User_address.string_of_kind
