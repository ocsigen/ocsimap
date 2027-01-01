open%shared Eliom.Content

type%shared t =
  | Accessibility
  | Back
  | Bed
  | Bicycle
  | Bookmark
  | Briefcase
  | Camera
  | Car
  | Clock
  | Close
  | Coffee
  | Croissant
  | Cross
  | Cutlery
  | Download
  | Flag
  | Footprints
  | Globe
  | Heart
  | House
  | Landmark
  | Locate
  | Log_out
  | Map
  | Map_pin
  | Minus
  | Navigation
  | Pause
  | Pencil
  | Play
  | Plus
  | Replay
  | Route
  | Search
  | Share
  | Star
  | Swap
  | Train
  | Trash
  | Trees
  | User

let%shared size = 24.
let%shared path d = Svg.F.path ~a:[Svg.F.a_d d] []

let%shared circle x y r =
  Svg.F.(circle ~a:[a_cx (x, None); a_cy (y, None); a_r (r, None)] [])

let%shared line x1 y1 x2 y2 =
  Svg.F.(
    line
      ~a:[a_x1 (x1, None); a_y1 (y1, None); a_x2 (x2, None); a_y2 (y2, None)]
      []
  )

let%shared rect x y width height rx =
  Svg.F.(
    rect
      ~a:
        [ a_x (x, None)
        ; a_y (y, None)
        ; a_width (width, None)
        ; a_height (height, None)
        ; a_rx (rx, None)
        ]
      []
  )

(* Drawings of the Lucide set (https://lucide.dev): see LICENSE.lucide. *)
let%shared shapes = function
  | Accessibility ->
      [ circle 16. 4. 1.
      ; path "m18 19 1-7-6 1"
      ; path "m5 8 3-3 5.5 3-2.36 3.5"
      ; path "M4.24 14.5a5 5 0 0 0 6.88 6"
      ; path "M13.76 17.5a5 5 0 0 0-6.88-6"
      ]
  | Back -> [path "m12 19-7-7 7-7"; path "M19 12H5"]
  | Bed ->
      [ path "M2 20v-8a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v8"
      ; path "M4 10V6a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v4"
      ; path "M12 4v6"
      ; path "M2 18h20"
      ]
  | Bicycle ->
      [ circle 18.5 17.5 3.5
      ; circle 5.5 17.5 3.5
      ; circle 15. 5. 1.
      ; path "M12 17.5V14l-3-3 4-3 2 3h2"
      ]
  | Bookmark ->
      [ path
          "M17 3a2 2 0 0 1 2 2v15a1 1 0 0 1-1.496.868l-4.512-2.578a2 2 0 0 \
           0-1.984 0l-4.512 2.578A1 1 0 0 1 5 20V5a2 2 0 0 1 2-2z"
      ]
  | Briefcase ->
      [path "M16 20V4a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"; rect 2. 6. 20. 14. 2.]
  | Camera ->
      [ path
          "M13.997 4a2 2 0 0 1 1.76 1.05l.486.9A2 2 0 0 0 18.003 7H20a2 2 0 0 \
           1 2 2v9a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2h1.997a2 2 0 0 \
           0 1.759-1.048l.489-.904A2 2 0 0 1 10.004 4z"
      ; circle 12. 13. 3.
      ]
  | Car ->
      [ path
          "M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9C18.7 10.6 16 10 16 \
           10s-1.3-1.4-2.2-2.3c-.5-.4-1.1-.7-1.8-.7H5c-.6 0-1.1.4-1.4.9l-1.4 \
           2.9A3.7 3.7 0 0 0 2 12v4c0 .6.4 1 1 1h2"
      ; circle 7. 17. 2.
      ; path "M9 17h6"
      ; circle 17. 17. 2.
      ]
  | Clock -> [circle 12. 12. 10.; path "M12 6v6l4 2"]
  | Close -> [path "M18 6 6 18"; path "m6 6 12 12"]
  | Coffee ->
      [ path "M10 2v2"
      ; path "M14 2v2"
      ; path
          "M16 8a1 1 0 0 1 1 1v8a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V9a1 1 0 0 1 \
           1-1h14a4 4 0 1 1 0 8h-1"
      ; path "M6 2v2"
      ]
  | Croissant ->
      [ path "M10.2 18H4.774a1.5 1.5 0 0 1-1.352-.97 11 11 0 0 1 .132-6.487"
      ; path "M18 10.2V4.774a1.5 1.5 0 0 0-.97-1.352 11 11 0 0 0-6.486.132"
      ; path "M18 5a4 3 0 0 1 4 3 2 2 0 0 1-2 2 10 10 0 0 0-5.139 1.42"
      ; path "M5 18a3 4 0 0 0 3 4 2 2 0 0 0 2-2 10 10 0 0 1 1.42-5.14"
      ; path
          "M8.709 2.554a10 10 0 0 0-6.155 6.155 1.5 1.5 0 0 0 .676 1.626l9.807 \
           5.42a2 2 0 0 0 2.718-2.718l-5.42-9.807a1.5 1.5 0 0 0-1.626-.676"
      ]
  | Cross ->
      [ path
          "M4 9a2 2 0 0 0-2 2v2a2 2 0 0 0 2 2h4a1 1 0 0 1 1 1v4a2 2 0 0 0 2 \
           2h2a2 2 0 0 0 2-2v-4a1 1 0 0 1 1-1h4a2 2 0 0 0 2-2v-2a2 2 0 0 \
           0-2-2h-4a1 1 0 0 1-1-1V4a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4a1 1 0 0 \
           1-1 1z"
      ]
  | Cutlery ->
      [ path "M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"
      ; path "M7 2v20"
      ; path "M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2zm0 0v7"
      ]
  | Download ->
      [ path "M12 15V3"
      ; path "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"
      ; path "m7 10 5 5 5-5"
      ]
  | Flag ->
      [ path
          "M4 22V4a1 1 0 0 1 .4-.8A6 6 0 0 1 8 2c3 0 5 2 7.333 2q2 0 \
           3.067-.8A1 1 0 0 1 20 4v10a1 1 0 0 1-.4.8A6 6 0 0 1 16 16c-3 \
           0-5-2-8-2a6 6 0 0 0-4 1.528"
      ]
  | Footprints ->
      [ path
          "M4 16v-2.38C4 11.5 2.97 10.5 3 8c.03-2.72 1.49-6 4.5-6C9.37 2 10 \
           3.8 10 5.5c0 3.11-2 5.66-2 8.68V16a2 2 0 1 1-4 0"
      ; path
          "M20 20v-2.38c0-2.12 1.03-3.12 1-5.62-.03-2.72-1.49-6-4.5-6C14.63 6 \
           14 7.8 14 9.5c0 3.11 2 5.66 2 8.68V20a2 2 0 1 0 4 0"
      ; path "M16 17h4"
      ; path "M4 13h4"
      ]
  | Globe ->
      [ circle 12. 12. 10.
      ; path "M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"
      ; path "M2 12h20"
      ]
  | Heart ->
      [ path
          "M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 \
           22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 \
           15c-1.5-1.5-3-3.2-3-5.5"
      ]
  | House ->
      [ path "M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8"
      ; path
          "M3 10a2 2 0 0 1 .709-1.528l7-6a2 2 0 0 1 2.582 0l7 6A2 2 0 0 1 21 \
           10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"
      ]
  | Landmark ->
      [ path "M10 18v-7"
      ; path
          "M11.119 2.205a2 2 0 0 1 1.762 0l7.84 3.846A.5.5 0 0 1 20.5 \
           7h-17a.5.5 0 0 1-.22-.949z"
      ; path "M14 18v-7"
      ; path "M18 18v-7"
      ; path "M3 22h18"
      ; path "M6 18v-7"
      ]
  | Locate ->
      [ line 2. 12. 5. 12.
      ; line 19. 12. 22. 12.
      ; line 12. 2. 12. 5.
      ; line 12. 19. 12. 22.
      ; circle 12. 12. 7.
      ; circle 12. 12. 3.
      ]
  | Log_out ->
      [ path "m16 17 5-5-5-5"
      ; path "M21 12H9"
      ; path "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"
      ]
  | Map ->
      [ path
          "M14.106 5.553a2 2 0 0 0 1.788 0l3.659-1.83A1 1 0 0 1 21 \
           4.619v12.764a1 1 0 0 1-.553.894l-4.553 2.277a2 2 0 0 1-1.788 \
           0l-4.212-2.106a2 2 0 0 0-1.788 0l-3.659 1.83A1 1 0 0 1 3 \
           19.381V6.618a1 1 0 0 1 .553-.894l4.553-2.277a2 2 0 0 1 1.788 0z"
      ; path "M15 5.764v15"
      ; path "M9 3.236v15"
      ]
  | Map_pin ->
      [ path
          "M20 10c0 4.993-5.539 10.193-7.399 11.799a1 1 0 0 1-1.202 0C9.539 \
           20.193 4 14.993 4 10a8 8 0 0 1 16 0"
      ; circle 12. 10. 3.
      ]
  | Minus -> [path "M5 12h14"]
  | Navigation -> [path "M12 2 19 21 12 17 5 21z"]
  | Pause -> [rect 14. 3. 5. 18. 1.; rect 5. 3. 5. 18. 1.]
  | Pencil ->
      [ path
          "M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 \
           0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 \
           .83-.497z"
      ; path "m15 5 4 4"
      ]
  | Play ->
      [ path
          "M5 5a2 2 0 0 1 3.008-1.728l11.997 6.998a2 2 0 0 1 .003 3.458l-12 \
           7A2 2 0 0 1 5 19z"
      ]
  | Plus -> [path "M5 12h14"; path "M12 5v14"]
  | Replay ->
      [path "M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"; path "M3 3v5h5"]
  | Route ->
      [ path "M9 5h8.5a1 1 0 0 1 0 7h-11a1 1 0 0 0 0 7H15"
      ; circle 18. 19. 3.
      ; circle 6. 5. 3.
      ]
  | Search -> [path "m21 21-4.34-4.34"; circle 11. 11. 8.]
  | Share ->
      [ circle 18. 5. 3.
      ; circle 6. 12. 3.
      ; circle 18. 19. 3.
      ; line 8.59 13.51 15.42 17.49
      ; line 15.41 6.51 8.59 10.49
      ]
  | Star ->
      [ path
          "M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.12 2.12 0 0 0 1.595 \
           1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.12 2.12 0 0 \
           0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.12 2.12 \
           0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.12 2.12 \
           0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.12 \
           2.12 0 0 0 1.597-1.16z"
      ]
  | Swap ->
      [ path "m21 16-4 4-4-4"
      ; path "M17 20V4"
      ; path "m3 8 4-4 4 4"
      ; path "M7 4v16"
      ]
  | Train ->
      [ path "M8 3.1V7a4 4 0 0 0 8 0V3.1"
      ; path "m9 15-1-1"
      ; path "m15 15 1-1"
      ; path "M9 19c-2.8 0-5-2.2-5-5v-4a8 8 0 0 1 16 0v4c0 2.8-2.2 5-5 5Z"
      ; path "m8 19-2 3"
      ; path "m16 19 2 3"
      ]
  | Trees ->
      [ path "M10 10v.2A3 3 0 0 1 8.9 16H5a3 3 0 0 1-1-5.8V10a3 3 0 0 1 6 0"
      ; path "M7 16v6"
      ; path "M13 19v3"
      ; path
          "M12 19h8.3a1 1 0 0 0 .7-1.7L18 14h.3a1 1 0 0 0 .7-1.7L16 9h.2a1 1 0 \
           0 0 .8-1.7L13 3l-1.4 1.5"
      ]
  | Trash ->
      [ path "M3 6h18"
      ; path "M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"
      ; path "M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"
      ]
  | User -> [path "M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"; circle 12. 7. 4.]

let%shared drawing icon = Svg.F.(g ~a:[a_class ["ocsimap-icon"]] (shapes icon))

let%shared view icon =
  Html.F.svg
    ~a:
      Svg.F.
        [ a_class ["ocsimap-icon"]
        ; a_viewBox (0., 0., size, size)
        ; a_aria "hidden" ["true"]
        ]
    (shapes icon)

let%shared of_category = function
  | Ocsimap_domain.Category.Restaurant -> Cutlery
  | Cafe -> Coffee
  | Bakery -> Croissant
  | Pharmacy -> Cross
  | Museum -> Landmark
  | Park -> Trees
  | Hotel -> Bed
  | Station -> Train

let%shared of_travel_mode = function
  | Ocsimap_domain.Travel_mode.Walking -> Footprints
  | Cycling -> Bicycle
  | Driving -> Car

let%shared of_address_kind = function
  | Ocsimap_domain.User_address.Home -> House
  | Work -> Briefcase

let%shared of_symbol = function
  | Ocsimap_domain.Saved_list.Heart -> Heart
  | Flag -> Flag
  | Star -> Star
  | Coffee -> Coffee
  | Trees -> Trees
  | Bicycle -> Bicycle
