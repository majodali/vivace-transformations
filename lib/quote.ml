(** Text in double quotes as JSON writes it, with its escapes (RFC 8259, 7). *)

let write s =
  let b = Buffer.create (String.length s + 2) in
  Buffer.add_char b '"';
  String.iter
    (function
      | '"' -> Buffer.add_string b "\\\""
      | '\\' -> Buffer.add_string b "\\\\"
      | '\n' -> Buffer.add_string b "\\n"
      | '\r' -> Buffer.add_string b "\\r"
      | '\t' -> Buffer.add_string b "\\t"
      | '\b' -> Buffer.add_string b "\\b"
      | '\012' -> Buffer.add_string b "\\f"
      | c when c < ' ' -> Printf.bprintf b "\\u%04x" (Char.code c)
      | c -> Buffer.add_char b c)
    s;
  Buffer.add_char b '"';
  Buffer.contents b

(** Text in single quotes as SQL writes it: each of them in it is doubled. *)
let write_single s =
  "'" ^ String.concat "''" (String.split_on_char '\'' s) ^ "'"

let read_single s at : (string * int, string) result option =
  let n = String.length s in
  let b = Buffer.create 16 in
  let rec go i =
    if i >= n then Error "This text is not closed."
    else if s.[i] <> '\'' then (
      Buffer.add_char b s.[i];
      go (i + 1))
    else if i + 1 < n && s.[i + 1] = '\'' then (
      Buffer.add_char b '\'';
      go (i + 2))
    else Ok (Buffer.contents b, i + 1)
  in
  if at >= n || s.[at] <> '\'' then None else Some (go (at + 1))

exception Bad of string

(** The text whose opening quote is at [at], and where it ends; or why it is not
    one. [None] when no quote is there. *)
let read s at : (string * int, string) result option =
  let n = String.length s in
  let hex at =
    let digit c =
      match c with
      | '0' .. '9' -> Char.code c - 48
      | 'a' .. 'f' -> Char.code c - 87
      | 'A' .. 'F' -> Char.code c - 55
      | _ -> raise (Bad "`\\u` is followed by four hexadecimal digits.")
    in
    if at + 4 > n then raise (Bad "This text is not closed.")
    else
      List.fold_left (fun v i -> (v * 16) + digit s.[at + i]) 0 [ 0; 1; 2; 3 ]
  in
  let half =
    Bad "This text has half of a character in two parts (`\\ud800`)."
  in
  let b = Buffer.create 16 in
  let rec go i =
    if i >= n then raise (Bad "This text is not closed.")
    else
      match s.[i] with
      | '"' -> i + 1
      | '\\' when i + 1 >= n -> raise (Bad "This text is not closed.")
      | '\\' -> (
          let put c =
            Buffer.add_char b c;
            go (i + 2)
          in
          match s.[i + 1] with
          | ('"' | '\\' | '/') as c -> put c
          | 'n' -> put '\n'
          | 'r' -> put '\r'
          | 't' -> put '\t'
          | 'b' -> put '\b'
          | 'f' -> put '\012'
          | 'u' ->
              let u = hex (i + 2) in
              let u, next =
                if u >= 0xd800 && u < 0xdc00 then
                  if i + 7 < n && s.[i + 6] = '\\' && s.[i + 7] = 'u' then
                    let low = hex (i + 8) in
                    if low >= 0xdc00 && low < 0xe000 then
                      (0x10000 + ((u - 0xd800) lsl 10) + (low - 0xdc00), i + 12)
                    else raise half
                  else raise half
                else if u >= 0xdc00 && u < 0xe000 then raise half
                else (u, i + 6)
              in
              Buffer.add_utf_8_uchar b (Uchar.of_int u);
              go next
          | c ->
              raise
                (Bad (Printf.sprintf "`\\%c` is not one of JSON's escapes." c)))
      | c when c < ' ' ->
          raise
            (Bad
               "This text has a line end or another control character in it. \
                JSON writes those with an escape, or it is not closed.")
      | c ->
          Buffer.add_char b c;
          go (i + 1)
  in
  if at >= n || s.[at] <> '"' then None
  else
    match go (at + 1) with
    | exception Bad why -> Some (Error why)
    | stop -> Some (Ok (Buffer.contents b, stop))
