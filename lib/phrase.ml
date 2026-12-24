(* Copied from majodali/vivace, lib/phrase.ml, at 2bd2a46 (CC0), but for
   [normalise], which here keeps the spaces inside double quotes. *)

(** Phrase templates: "{traveller} has a valid passport". A slot names a
    kind of thing; the rest is matched as written, ignoring case. *)

type part = Text of string | Slot of string
type t = part list

let normalise s =
  let b = Buffer.create (String.length s) in
  let quote = ref false and space = ref false in
  String.iter
    (fun c ->
      if c = '"' then quote := not !quote;
      if c <> ' ' || !quote || not !space then Buffer.add_char b c;
      space := c = ' ')
    (String.trim s);
  Buffer.contents b

let of_string s : t =
  let s = normalise s in
  let n = String.length s in
  let rec go i acc =
    if i >= n then List.rev acc
    else
      match String.index_from_opt s i '{' with
      | None -> List.rev (Text (String.sub s i (n - i)) :: acc)
      | Some j ->
          let k = String.index_from s j '}' in
          let acc =
            if j > i then Text (String.sub s i (j - i)) :: acc else acc
          in
          go (k + 1) (Slot (String.sub s (j + 1) (k - j - 1)) :: acc)
  in
  go 0 []

let render (t : t) args =
  let rec go parts args =
    match (parts, args) with
    | [], _ -> []
    | Text s :: rest, _ -> s :: go rest args
    | Slot _ :: rest, a :: args -> a :: go rest args
    | Slot k :: rest, [] -> ("{" ^ k ^ "}") :: go rest []
  in
  String.concat "" (go t args)

let to_string t = render t []
let slots t = List.filter_map (function Slot k -> Some k | Text _ -> None) t

let has_at ~lower ~at piece =
  let p = String.lowercase_ascii piece in
  let n = String.length p in
  at + n <= String.length lower && String.sub lower at n = p

(** Match a text against a template, each slot taking one of the names declared
    for its kind. Returns the names as declared. *)
let match_strict ?(scan = fun _ -> None) (t : t)
    ~(names : string -> string list) text =
  let s = normalise text in
  let lower = String.lowercase_ascii s in
  let len = String.length s in
  let rec go parts at acc =
    match parts with
    | [] -> if at = len then Some (List.rev acc) else None
    | Text p :: rest ->
        if has_at ~lower ~at p then go rest (at + String.length p) acc else None
    | Slot k :: rest -> (
        match scan k with
        | Some (scanner : string -> int -> int option) -> (
            (* A value, read where it stands. *)
            match scanner s at with
            | Some stop -> go rest stop (String.sub s at (stop - at) :: acc)
            | None -> None)
        | None ->
            let candidates =
              List.sort
                (fun a b -> compare (String.length b) (String.length a))
                (names k)
            in
            List.find_map
              (fun name ->
                if has_at ~lower ~at name then
                  go rest (at + String.length name) (name :: acc)
                else None)
              candidates)
  in
  go t 0 []

(** Every way a text matches a template: a name may end in more than one place
    where one declared name begins another. *)
let match_all ?(scan = fun _ -> None) (t : t) ~(names : string -> string list)
    text =
  let s = normalise text in
  let lower = String.lowercase_ascii s in
  let len = String.length s in
  let rec go parts at acc =
    match parts with
    | [] -> if at = len then [ List.rev acc ] else []
    | Text p :: rest ->
        if has_at ~lower ~at p then go rest (at + String.length p) acc else []
    | Slot k :: rest -> (
        match scan k with
        | Some (scanner : string -> int -> int option) -> (
            match scanner s at with
            | Some stop -> go rest stop (String.sub s at (stop - at) :: acc)
            | None -> [])
        | None ->
            List.concat_map
              (fun name ->
                if has_at ~lower ~at name then
                  go rest (at + String.length name) (name :: acc)
                else [])
              (List.sort_uniq compare (names k)))
  in
  go t 0 []

(** Match with each slot taking any text. Used to explain a near miss: the
    result pairs each slot's kind with what was written there. *)
let match_loose (t : t) text =
  let s = normalise text in
  let lower = String.lowercase_ascii s in
  let len = String.length s in
  let rec go parts at acc =
    match parts with
    | [] -> if at = len then Some (List.rev acc) else None
    | Text p :: rest ->
        if has_at ~lower ~at p then go rest (at + String.length p) acc else None
    | [ Slot k ] ->
        if at < len then
          Some (List.rev ((k, String.sub s at (len - at)) :: acc))
        else None
    | Slot k :: (Text p :: _ as rest) ->
        let rec try_from i =
          if i > len then None
          else if has_at ~lower ~at:i p then
            match go rest i ((k, String.sub s at (i - at)) :: acc) with
            | Some r -> Some r
            | None -> try_from (i + 1)
          else try_from (i + 1)
        in
        try_from (at + 1)
    | Slot _ :: Slot _ :: _ -> None
  in
  go t 0 []

let words t =
  List.concat_map
    (function
      | Text s -> String.split_on_char ' ' (String.lowercase_ascii s)
      | Slot _ -> [])
    t
  |> List.filter (fun w -> w <> "")
