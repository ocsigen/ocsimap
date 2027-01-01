let%shared page user =
  Panel.make Low ~title:[%i18n S.explore]
    ~cap:(Search_cap.make user (Search_cap.link ()))
    [Categories.make ()]
