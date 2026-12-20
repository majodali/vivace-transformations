(* Copied from majodali/vivace, lib/source.ml, at 2bd2a46 (CC0). *)

(** Reading a text as an outline: each line with the lines indented beneath it.
    Blank lines and comments (from [#]) are dropped. *)

type node = { line : int; text : string; children : node list }

exception Error of int * string

(** Where the comment of a line begins, if it has one: at a [#] that starts the
    line or follows a space, outside double quotes. *)
let comment_at s =
  let n = String.length s in
  let rec find i quoted =
    if i >= n then None
    else if s.[i] = '"' then find (i + 1) (not quoted)
    else if s.[i] = '#' && (not quoted) && (i = 0 || s.[i - 1] = ' ') then
      Some i
    else find (i + 1) quoted
  in
  find 0 false

let strip_comment s =
  match comment_at s with Some i -> String.sub s 0 i | None -> s

(** A [#] with a word straight after it, in the middle of a line, could begin a
    comment or belong to the words before it. It is refused. *)
let check_comment line_no s =
  match comment_at s with
  | Some i
    when String.trim (String.sub s 0 i) <> ""
         && i + 1 < String.length s
         && s.[i + 1] <> ' '
         && s.[i + 1] <> '#' ->
      let j =
        match String.index_from_opt s i ' ' with
        | Some j -> j
        | None -> String.length s
      in
      raise
        (Error
           ( line_no,
             Printf.sprintf
               "\"%s\" could begin a comment or belong to the words before it. \
                For a comment, put a space after the `#`. To keep it in the \
                words, put them in double quotes."
               (String.sub s i (j - i)) ))
  | _ -> ()

(** Every line of a text that [check_comment] refuses. *)
let comment_problems text : (int * string) list =
  String.split_on_char '\n' text
  |> List.mapi (fun i raw ->
      try
        check_comment (i + 1) raw;
        None
      with Error (l, m) -> Some (l, m))
  |> List.filter_map Fun.id

let indent_of line_no s =
  let n = String.length s in
  let rec go i =
    if i >= n then i
    else
      match s.[i] with
      | ' ' -> go (i + 1)
      | '\t' -> raise (Error (line_no, "Indent with spaces, not tabs."))
      | _ -> i
  in
  go 0

let parse text : node list =
  let lines =
    String.split_on_char '\n' text
    |> List.mapi (fun i raw ->
        let raw =
          if raw <> "" && raw.[String.length raw - 1] = '\r' then
            String.sub raw 0 (String.length raw - 1)
          else raw
        in
        check_comment (i + 1) raw;
        let s = strip_comment raw in
        if String.trim s = "" then None
        else Some (i + 1, indent_of (i + 1) s, String.trim s))
    |> List.filter_map Fun.id
  in
  (* [block indent lines] reads the nodes at exactly [indent]. *)
  let rec block indent lines =
    match lines with
    | (n, i, text) :: rest when i = indent ->
        let children, rest =
          match rest with
          | (_, j, _) :: _ when j > indent -> block j rest
          | _ -> ([], rest)
        in
        let siblings, rest = block indent rest in
        ({ line = n; text; children } :: siblings, rest)
    | (n, i, _) :: _ when i > indent ->
        raise
          (Error
             ( n,
               "This line is indented differently from the lines it sits with."
             ))
    | _ -> ([], lines)
  in
  match lines with
  | [] -> []
  | (_, i, _) :: _ -> (
      match block i lines with
      | nodes, [] -> nodes
      | _, (n, _, _) :: _ ->
          raise
            (Error
               (n, "This line is indented less than the first line of the file."))
      )
