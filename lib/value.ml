(* Values and how they compare. The scanners and the comparisons are copied from
   majodali/vivace, lib/model.ml, at 2bd2a46 (CC0). *)

let built_in = [ "date"; "number"; "text" ]

type comparison = { words : string; holds : int -> bool }
(** A comparison as written, and whether it holds given how the left side
    compares with the right. *)

let equal = { words = "is"; holds = (fun c -> c = 0) }

let comparisons kind =
  match kind with
  | "date" ->
      [
        { words = "is on or before"; holds = (fun c -> c <= 0) };
        { words = "is on or after"; holds = (fun c -> c >= 0) };
        { words = "is before"; holds = (fun c -> c < 0) };
        { words = "is after"; holds = (fun c -> c > 0) };
        equal;
      ]
  | "number" ->
      [
        { words = "is less than"; holds = (fun c -> c < 0) };
        { words = "is more than"; holds = (fun c -> c > 0) };
        { words = "is at most"; holds = (fun c -> c <= 0) };
        { words = "is at least"; holds = (fun c -> c >= 0) };
        equal;
      ]
  | _ -> [ equal ]

let digit c = c >= '0' && c <= '9'

let scan_date s at =
  let ok i = at + i < String.length s && digit s.[at + i] in
  let dash i = at + i < String.length s && s.[at + i] = '-' in
  if
    ok 0 && ok 1 && ok 2 && ok 3 && dash 4 && ok 5 && ok 6 && dash 7 && ok 8
    && ok 9
    && not (ok 10)
  then
    (* A day that exists. *)
    let num i = int_of_string (String.sub s (at + i) 2) in
    let year = int_of_string (String.sub s at 4) and month = num 5 in
    let leap = (year mod 4 = 0 && year mod 100 <> 0) || year mod 400 = 0 in
    let days =
      match month with
      | 2 -> if leap then 29 else 28
      | 4 | 6 | 9 | 11 -> 30
      | _ -> 31
    in
    if month >= 1 && month <= 12 && num 8 >= 1 && num 8 <= days then
      Some (at + 10)
    else None
  else None

let scan_number s at =
  let n = String.length s in
  let rec digits i = if i < n && digit s.[i] then digits (i + 1) else i in
  let start = if at < n && s.[at] = '-' then at + 1 else at in
  let whole = digits start in
  if whole = start then None
  else if whole + 1 < n && s.[whole] = '.' && digit s.[whole + 1] then
    Some (digits (whole + 1))
  else Some whole

(** Whole days, in figures: no sign and no fraction. *)
let scan_days s at =
  let n = String.length s in
  let rec digits i = if i < n && digit s.[i] then digits (i + 1) else i in
  let stop = digits at in
  if stop = at || (stop < n && (s.[stop] = '.' || s.[stop] = ',')) then None
  else Some stop

(** A number is its value: `1`, `1.0` and `01` are one number, written `1`. It
    is worked out on the figures, so none is lost however many there are. *)
let canon_number w =
  let n = String.length w in
  let minus = n > 0 && w.[0] = '-' in
  let start = if minus then 1 else 0 in
  let dot = Option.value (String.index_opt w '.') ~default:n in
  let rec first i = if i < dot - 1 && w.[i] = '0' then first (i + 1) else i in
  let rec last i = if i > dot && w.[i] = '0' then last (i - 1) else i in
  let start = first start and stop = last (n - 1) in
  let stop = if stop <= dot then dot else stop + 1 in
  let figures = String.sub w start (stop - start) in
  if minus && figures <> "0" then "-" ^ figures else figures

let scan_text s at =
  let n = String.length s in
  if at < n && s.[at] = '"' then
    match String.index_from_opt s (at + 1) '"' with
    | Some j -> Some (j + 1)
    | None -> None
  else None

let order kind a b =
  match kind with
  | "number" -> compare (float_of_string a) (float_of_string b)
  | "text" -> compare a b
  | _ -> compare (String.lowercase_ascii a) (String.lowercase_ascii b)

let scan = function
  | "date" -> Some scan_date
  | "number" -> Some scan_number
  | "text" -> Some scan_text
  | _ -> None

let written = function
  | "date" -> "A date is a day that exists, written as 2027-04-03."
  | "number" -> "A number is written in figures: 95 or 9.5."
  | "text" -> "A text is written in double quotes."
  | _ -> ""
