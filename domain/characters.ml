let count text =
  let starts_character byte = Char.code byte land 0xC0 <> 0x80 in
  String.fold_left
    (fun count byte -> if starts_character byte then count + 1 else count)
    0 text
