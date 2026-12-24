(** Small helpers on text, shared by the readers. *)

let lower = String.lowercase_ascii
let same a b = lower a = lower b
let quoted s = "\"" ^ s ^ "\""

let key text =
  match String.index_opt text ':' with
  | None -> None
  | Some i ->
      Some
        ( lower (String.trim (String.sub text 0 i)),
          String.trim (String.sub text (i + 1) (String.length text - i - 1)) )

let starts p s =
  String.length s >= String.length p
  && lower (String.sub s 0 (String.length p)) = lower p

let after p s =
  let n = String.length p in
  String.trim (String.sub s n (String.length s - n))

(** Cut at each comma outside double quotes. *)
let commas s =
  let parts = ref [] and b = Buffer.create 32 and quote = ref false in
  String.iter
    (fun c ->
      if c = '"' then quote := not !quote;
      if c = ',' && not !quote then (
        parts := Buffer.contents b :: !parts;
        Buffer.clear b)
      else Buffer.add_char b c)
    s;
  List.rev (Buffer.contents b :: !parts)
  |> List.map String.trim
  |> List.filter (fun x -> x <> "")

(** A kind with its article. *)
let a s =
  if s <> "" && String.contains "aeiou" (Char.lowercase_ascii s.[0]) then
    "an " ^ s
  else "a " ^ s

let count n one many = Printf.sprintf "%d %s" n (if n = 1 then one else many)

let rec and_list = function
  | [] -> ""
  | [ a ] -> a
  | [ a; b ] -> a ^ " and " ^ b
  | a :: rest -> a ^ ", " ^ and_list rest

(** Whether every [{] closes and nothing nests. *)
let braces_ok s =
  let ok = ref true and inside = ref false and filled = ref false in
  String.iter
    (fun c ->
      match c with
      | '{' ->
          if !inside then ok := false;
          inside := true;
          filled := false
      | '}' ->
          if (not !inside) || not !filled then ok := false;
          inside := false
      | ' ' -> ()
      | _ -> if !inside then filled := true)
    s;
  !ok && not !inside
