val%client get : unit -> Ocsimap_domain.Location.t option Lwt.t
(** Where the device is. The browser asks the user first. [None] if they refuse
    or if the device does not know soon enough. *)
