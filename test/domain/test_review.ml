open Ocsimap_domain

let test_check () =
  let check name expected text =
    Alcotest.(check (option (option string)))
      name expected
      (Option.map
         (fun {Review.text; _} -> text)
         (Review.check {rating = Four; text})
      )
  in
  let long = String.concat "" (List.init Review.longest_text (fun _ -> "é")) in
  check "no text" (Some None) None;
  check "only spaces" (Some None) (Some " \n ");
  check "spaces around" (Some (Some "Calme")) (Some " Calme\n");
  check "long" (Some (Some long)) (Some long);
  check "too long" None (Some (long ^ "e"))

let suite = "Review", [Alcotest.test_case "check" `Quick test_check]
