open%shared Eliom.Content.Html.F

let%shared make colour contents =
  header ~a:[a_class ["ocsimap-cap"; Colour.css_class colour]] contents

let%shared titled ?action colour ~back contents =
  make colour
    (Control.icon_link Back [%i18n S.back ~capitalize:true] back
    :: div ~a:[a_class ["ocsimap-cap-title"]] contents
    :: Option.to_list action
    )
