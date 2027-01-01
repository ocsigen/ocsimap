open%shared Eliom.Content

type%shared size = {width : float; height : float}

let%shared small = {width = 36.; height = 40.}
let%shared large = {width = 46.; height = 54.}
let%shared size_for = function None -> small | Some _ -> large

(* Width of the white edge around the cap. *)
let%shared edge = 3.

(* A rectangle under a half circle, centred on the vertical axis. *)
let%shared arch cls ~width ~top ~bottom =
  let radius = width /. 2. in
  let outline =
    Printf.sprintf "M%g %gV%gA%g %g 0 0 1 %g %gV%gz" (-.radius) bottom
      (top +. radius) radius radius radius (top +. radius) bottom
  in
  Svg.F.(path ~a:[a_class [cls]; a_d outline] [])

let%shared icon ~y ~size name =
  let corner = -.size /. 2. in
  let ratio = size /. Icon.size in
  Svg.F.(
    g
      ~a:
        [ a_transform
            [`Translate (corner, Some (y +. corner)); `Scale (ratio, Some ratio)]
        ]
      [Icon.drawing name]
  )

let%shared drawing ?number colour name =
  let {width; height} = size_for number in
  let cap bottom =
    arch "ocsimap-milestone-cap"
      ~width:(width -. (2. *. edge))
      ~top:(edge -. height) ~bottom
  in
  let contents =
    match number with
    | None -> [cap (-.edge); icon ~y:(-19.) ~size:18. name]
    | Some number ->
        [ cap (-21.)
        ; icon ~y:(-35.) ~size:19. name
        ; Svg.F.(
            text
              ~a:[a_class ["ocsimap-milestone-number"]; a_y_list [-6., None]]
              [txt number]
          )
        ]
  in
  Svg.F.(
    g
      ~a:[a_class ["ocsimap-milestone"; Colour.css_class colour]]
      (arch "ocsimap-milestone-stone" ~width ~top:(-.height) ~bottom:0.
      :: contents
      )
  )

let%shared view ?number colour name =
  let {width; height} = size_for number in
  Html.F.svg
    ~a:
      Svg.F.
        [ a_viewBox (-.width /. 2., -.height, width, height)
        ; a_width (width, None)
        ; a_height (height, None)
        ; a_aria "hidden" ["true"]
        ]
    [drawing ?number colour name]
