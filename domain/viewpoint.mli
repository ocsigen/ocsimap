(** Where the map is looked at from. *)

type t =
  { at : Lonlat.t
  ; height : float
        (** Where this position is seen in the middle of the window: from 0, at
            the bottom, to 1. *)
  ; zoom : float  (** As in {!Camera}. *)
  ; bearing : float
        (** The direction of the top of the window, in degrees clockwise from the
            north. *)
  ; pitch : float  (** In degrees, 0 when seen from above. *)
  }

val turn : from:float -> float -> float
(** The shortest way between two directions, from -180 to 180 degrees. *)

val between : t -> t -> float -> t
(** On the way from the first one, at 0, to the second one, at 1. *)

val flight : t -> t -> float
(** A comfortable duration for this way, in seconds: 0 if nothing changes. *)
