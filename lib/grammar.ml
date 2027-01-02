(** A grammar: how the models of one metamodel are written as text, read from
    its document, NAME.grammar, and checked against the metamodel.

    It is made to run both ways, so it decides nothing: it has fixed words,
    names, values, repetition, and plain facts of the metamodel. A condition is
    what must hold for a line to be printed, and what to state when the line is
    parsed. *)

type item =
  | Fixed of string
  | Name_of of string  (** the name of the thing so called here *)
  | Value of string
  | Quoted of string  (** a text, as JSON writes one *)
  | Single of string  (** a text, as SQL writes one *)
  | As_name of string  (** a text that is held to what a name can be *)
  | Part of int * string  (** another part, of the thing so called here *)

type line = {
  at : int;
  own : bool;  (** on a line of its own, further in *)
  items : item list;
  binds : (string * string) list;
      (** names first given in this line, and their kinds *)
  whens : Condition.t list;  (** plain facts, of [Ref] and [Lit] only *)
  wheres : Condition.t list;
      (** the same, said elsewhere in the text: what the names of the line are
          found by. They can speak of things that the line does not name. *)
}

type layout =
  | Joined
  | Own_line of string
      (** each on a line of its own, further in, with this between *)
  | Between of string
  | Lines of int  (** this many line ends between *)

type piece =
  | Write of line
  | Each of {
      var : string;
      kind : string;
      any_order : bool;
          (** its order in a text is not held to that elsewhere *)
      by_place : (int * string) option;
          (** it goes through what an earlier list put, by this fact that keeps
              an order, in the thing so called here: one after the other, and
              all of them *)
      layout : layout;
      line : line;
    }  (** with [wheres], it names again what is written elsewhere *)
  | Mixed of layout * piece list
      (** [Each]s that can stand among each other in a text, each laid out by
          this alone. Printing writes one after the other. *)
  | Either of line list
  | Maybe of line
  | Blank  (** a blank line, if there is something on both sides *)

type part = {
  at : int;
  heading : string;
  phrase : Phrase.t;
  slot : (string * string) option;  (** none for the first part: the whole *)
  body : piece list;
}

type chars = char -> bool

type word = { first : chars; rest : chars option }
(** One of [first] and any number of [rest]; or, without [rest], one or more of
    [first]. *)

type skip = One of char | To_line_end of string

type quotes =
  | Never
  | Allowed
      (** a name can also be read in double quotes, and none is printed *)
  | Needed
      (** what is no name otherwise is one in double quotes, and only that *)

type t = {
  name : string;
  about : string;
  of_ : Metamodel.t;
  word : word;  (** what a name can be *)
  word_written : string;
  any_case : bool;  (** capitals are read as small letters *)
  in_quotes : quotes;
  reserved : string list;  (** words that no name can be *)
  skip : skip list;
  parts : part list;
}

type checked = { grammar : t; problems : (int * string) list }

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** Whether a name can be written, and so be read again. *)
let fits (g : t) name =
  name <> ""
  && g.word.first name.[0]
  && String.for_all
       (Option.value g.word.rest ~default:g.word.first)
       (String.sub name 1 (String.length name - 1))

(** Whether a name can go on with a character. *)
let in_name (g : t) c =
  (Option.value g.word.rest ~default:g.word.first)
    (if g.any_case then Char.lowercase_ascii c else c)

(** Whether a name written right after a text would be one word with it. *)
let goes_on g s = s <> "" && in_name g s.[String.length s - 1]

(** What is compared when a text is parsed. *)
let as_read (g : t) s = if g.any_case then Words.lower s else s

(** Pieces, with what is mixed as if it were not. *)
let flat = List.concat_map (function Mixed (_, eaches) -> eaches | p -> [ p ])

let mentions v (w : Condition.t) =
  match w.body with
  | Fact (_, args) -> List.mem (Condition.Ref v) args
  | _ -> false

(** Whether a name matters to a line, and is not only passed on the way to
    finding another. *)
let matters (l : line) v =
  List.mem_assoc v l.binds
  || List.exists
       (function Name_of x | Part (_, x) -> x = v | _ -> false)
       l.items
  || List.exists (mentions v) l.whens

(** What a name in double quotes can be, where they are needed. *)
let fits_quotes name =
  let n = String.length name in
  n > 0
  && name.[0] <> ' '
  && name.[n - 1] <> ' '
  && String.for_all
       (function
         | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' | '-' | '$' | ' ' -> true
         | _ -> false)
       name
  && not
       (List.exists
          (fun i -> name.[i] = ' ' && name.[i + 1] = ' ')
          (List.init (n - 1) Fun.id))

(** What a name can be, in words. *)
let names_written (g : t) =
  if g.in_quotes = Needed then
    g.word_written
    ^ "; or, in double quotes, letters, digits, single spaces, \"_\", \"-\" \
       and \"$\""
  else g.word_written

let reserved (g : t) name = List.mem (as_read g name) g.reserved

let grammar_of text : (string, int * string) result =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes -> (
      match
        List.find_map
          (fun (n : Source.node) ->
            match Words.key n.text with
            | Some ("of", v) when v <> "" -> Some v
            | _ -> None)
          nodes
      with
      | Some v -> Ok v
      | None -> Error (1, "A grammar names its metamodel: `of: NAME`."))

(** The text inside double quotes, if that is all there is. *)
let unquote s =
  let n = String.length s in
  if n > 2 && s.[0] = '"' && String.index_from_opt s 1 '"' = Some (n - 1) then
    Some (String.sub s 1 (n - 2))
  else None

(** [a letter or "_"], [letters, digits or "_"]. *)
let read_chars s : (chars, string) result =
  let split_or s =
    let rec go acc = function
      | [] -> [ List.rev acc ]
      | "or" :: rest -> List.rev acc :: go [] rest
      | w :: rest -> go (w :: acc) rest
    in
    go [] (String.split_on_char ' ' s |> List.filter (( <> ) ""))
    |> List.map (String.concat " ")
  in
  List.concat_map split_or (Words.commas s)
  |> List.filter (( <> ) "")
  |> List.fold_left
       (fun acc w ->
         Result.bind acc (fun f ->
             let either g = Ok (fun c -> f c || g c) in
             match w with
             | "a letter" | "letters" ->
                 either (fun c ->
                     (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z'))
             | "a small letter" | "small letters" ->
                 either (fun c -> c >= 'a' && c <= 'z')
             | "a digit" | "digits" -> either (fun c -> c >= '0' && c <= '9')
             | w -> (
                 match unquote w with
                 | Some cs -> either (String.contains cs)
                 | None -> Error w)))
       (Ok (fun _ -> false))

(** [FIRST, then REST]. *)
let read_word s : (word, string) result =
  let marker = ", then " in
  let n = String.length s and k = String.length marker in
  let rec find i =
    if i + k > n then None
    else if String.sub s i k = marker then Some i
    else find (i + 1)
  in
  let ( let* ) = Result.bind in
  match find 0 with
  | None ->
      let* first = read_chars s in
      Ok { first; rest = None }
  | Some i ->
      let* first = read_chars (String.sub s 0 i) in
      let* rest = read_chars (String.sub s (i + k) (n - i - k)) in
      Ok { first; rest = Some rest }

let read_skip s : (skip, string) result =
  let ending = " to the end of its line" in
  match s with
  | "spaces" -> Ok (One ' ')
  | "line ends" -> Ok (One '\n')
  | "commas" -> Ok (One ',')
  | s when String.ends_with ~suffix:ending s -> (
      match
        unquote (String.sub s 0 (String.length s - String.length ending))
      with
      | Some w -> Ok (To_line_end w)
      | None -> Error s)
  | s -> Error s

type heading = {
  node : Source.node;
  written : string;
  form : Phrase.t;
  gives : (string * string) option;
}

(** The first colon outside braces and quotes. *)
let cut_colon s =
  let n = String.length s in
  let rec go i inside quote =
    if i >= n then None
    else
      match s.[i] with
      | '"' -> go (i + 1) inside (not quote)
      | _ when quote -> go (i + 1) inside quote
      | '{' -> go (i + 1) true quote
      | '}' -> go (i + 1) false quote
      | ':' when not inside ->
          Some (String.sub s 0 i, String.trim (String.sub s (i + 1) (n - i - 1)))
      | _ -> go (i + 1) inside quote
  in
  go 0 false false

(** What a line writes, piece by piece. [scope] has the names given before; a
    [{t: kind}] gives one here. *)
let read_items (m : Metamodel.t) headings scope text :
    (item list * (string * string) list, string) result =
  let ( let* ) = Result.bind in
  let n = String.length text and lower = Words.lower text in
  let named binds inside =
    match Metamodel.cut_slot inside with
    | None, v -> (
        match Condition.find_var (scope @ binds) v with
        | Some (v, k) -> Ok (v, k, binds)
        | None ->
            Error
              (sprintf
                 "Nothing here is called {%s}. To give a name on this line, \
                  add its kind, as in `{x: %s}`, and a `when:` that finds it."
                 v v))
    | Some v, k -> (
        if Condition.find_var (scope @ binds) v <> None then
          Error (Condition.clash v)
        else
          let kind =
            match Metamodel.kind_of m k with
            | Some k -> Some k
            | None -> Metamodel.value_of m k
          in
          match kind with
          | Some k -> Ok (v, k, binds @ [ (v, k) ])
          | None -> Error (sprintf "%s is not a kind in %s." (quoted k) m.name))
  in
  let braces at =
    if at < n && text.[at] = '{' then
      Option.map
        (fun j -> (String.trim (String.sub text (at + 1) (j - at - 1)), j + 1))
        (String.index_from_opt text at '}')
    else None
  in
  let name_of = "the name of " in
  let is_thing k = not (Metamodel.is_value m k) in
  let rec go at items binds =
    if at >= n then Ok (List.rev items, binds)
    else if text.[at] = ' ' then go (at + 1) items binds
    else if text.[at] = '"' then
      match String.index_from_opt text (at + 1) '"' with
      | Some j when j > at + 1 ->
          go (j + 1)
            (Fixed (String.sub text (at + 1) (j - at - 1)) :: items)
            binds
      | _ -> Error "A text in double quotes is not closed, or is empty."
    else if Phrase.has_at ~lower ~at name_of then
      match braces (at + String.length name_of) with
      | None -> Error "`the name of` is followed by a name in braces: {t}."
      | Some (inside, j) -> (
          let* v, k, binds = named binds inside in
          match Metamodel.no_name m v k with
          | None ->
              let quotes = " in double quotes" in
              if Phrase.has_at ~lower ~at:j quotes then
                go
                  (j + String.length quotes)
                  (Fixed "\"" :: Name_of v :: Fixed "\"" :: items)
                  binds
              else go j (Name_of v :: items) binds
          | Some why -> Error why)
    else
      match braces at with
      | Some (inside, j) -> (
          let* v, k, binds = named binds inside in
          if is_thing k then
            Error
              (sprintf
                 "{%s} is a %s. Write `the name of {%s}`, or a part that \
                  writes it."
                 v k v)
          else
            let ways =
              [
                (" in double quotes", Quoted v);
                (" in single quotes", Single v);
                (" as a name", As_name v);
              ]
            in
            match
              List.find_opt (fun (w, _) -> Phrase.has_at ~lower ~at:j w) ways
            with
            | None -> go j (Value v :: items) binds
            | Some (way, _) when k <> "text" ->
                Error
                  (sprintf "{%s} is %s. Only a text is written%s." v (Words.a k)
                     way)
            | Some (way, item) ->
                go (j + String.length way) (item :: items) binds)
      | None -> (
          let mention i h =
            match (h.form, h.gives) with
            | [ Phrase.Text p; Phrase.Slot _ ], Some (_, kind)
              when Phrase.has_at ~lower ~at p ->
                Option.map
                  (fun (inside, j) -> (i, h, kind, inside, j))
                  (braces (at + String.length p))
            | _ -> None
          in
          match List.find_map Fun.id (List.mapi mention headings) with
          | None ->
              Error
                (sprintf
                   "I can't read %s. A line has texts in double quotes, `the \
                    name of {t}`, values as {s}, `{s} in double quotes`, `{s} \
                    in single quotes`, `{s} as a name`, and other parts (%s)."
                   (quoted (String.sub text at (n - at)))
                   (String.concat ", "
                      (List.filter_map
                         (fun h ->
                           if h.gives = None then None
                           else Some ("`" ^ h.written ^ "`"))
                         headings)))
          | Some (i, h, kind, inside, j) ->
              let* v, k, binds' = named binds inside in
              if binds' <> binds then
                Error
                  (sprintf
                     "A part is written for a thing named before, by `each`. \
                      Write {%s} here."
                     v)
              else if k <> kind then
                Error
                  (sprintf "`%s` writes a %s, and {%s} is a %s." h.written kind
                     v k)
              else go j (Part (i, v) :: items) binds)
  in
  go 0 [] []

let read ~(of_ : Metamodel.t) text : (checked, int * string) result =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes ->
      let problems = ref [] in
      let problem line s = problems := !problems @ [ (line, s) ] in
      let once line what r v =
        if !r <> None then
          problem line (sprintf "`%s:` is said twice. It is said once." what);
        r := Some v
      in
      let leaf (n : Source.node) =
        match n.children with
        | g :: _ -> problem g.line "Nothing belongs under this line."
        | [] -> ()
      in
      let name = ref None and about = ref None and of_name = ref None in
      let word = ref None and skip = ref None and text = ref [] in
      let any_case = ref None and reserved = ref None in
      let in_quotes = ref None in
      let read_words (c : Source.node) =
        let key = Words.key c.text in
        (match key with Some ("but not", "") -> () | _ -> leaf c);
        match key with
        | None when Words.same c.text "in any case" ->
            once c.line "in any case" any_case ()
        | None when Words.same c.text "or in double quotes" ->
            once c.line "or in double quotes" in_quotes (c.line, Allowed)
        | None when Words.same c.text "or in double quotes where needed" ->
            once c.line "or in double quotes" in_quotes (c.line, Needed)
        | Some ("but not", v) ->
            List.concat_map
              (fun (line, v) ->
                List.filter_map
                  (fun w ->
                    match unquote w with
                    | Some w -> Some w
                    | None ->
                        problem line
                          (sprintf
                             "I can't read %s. `but not:` lists the words that \
                              no name can be, in double quotes: `\"order\", \
                              \"table\"`."
                             (quoted w));
                        None)
                  (Words.commas v))
              ((c.line, v)
              :: List.map
                   (fun (n : Source.node) ->
                     leaf n;
                     (n.line, n.text))
                   c.children)
            |> once c.line "but not" reserved
        | Some ("name", v) -> (
            match read_word v with
            | Ok w -> once c.line "name" word (w, v)
            | Error e ->
                problem c.line
                  (sprintf
                     "I can't read %s as a sort of character. There are \
                      letters, small letters, digits, and characters in double \
                      quotes: `a letter or \"_\", then letters, digits or \
                      \"_\"`."
                     (quoted e)))
        | _ ->
            problem c.line
              "Under `words:` there is `name:`, which says what a name can be. \
               There can also be `in any case`, `or in double quotes`, with or \
               without `where needed`, and `but not:`."
      in
      List.iter
        (fun (n : Source.node) ->
          match Words.key n.text with
          | Some ("grammar", v) when v <> "" ->
              leaf n;
              once n.line "grammar" name v
          | Some ("of", v) when v <> "" ->
              leaf n;
              once n.line "of" of_name v
          | Some ("about", v) ->
              leaf n;
              once n.line "about" about v
          | Some ("words", "") -> List.iter read_words n.children
          | Some ("skip", v) ->
              leaf n;
              once n.line "skip" skip
                (List.filter_map
                   (fun s ->
                     match read_skip s with
                     | Ok s -> Some s
                     | Error e ->
                         problem n.line
                           (sprintf
                              "I can't read %s as something to skip. There are \
                               `spaces`, `line ends`, `commas`, and `\"#\" to \
                               the end of its line`."
                              (quoted e));
                         None)
                   (Words.commas v))
          | Some ("text", "") -> text := !text @ n.children
          | _ ->
              problem n.line
                (sprintf
                   "I don't understand %s at the top of a grammar. The top can \
                    hold: `grammar:`, `of:`, `about:`, `words:`, `skip:`, \
                    `text:`."
                   (quoted n.text)))
        nodes;
      if !name = None then
        problem 1 "A grammar starts with its name: `grammar: NAME`.";
      if !text = [] then problem 1 "A grammar has `text:`, which says it all.";

      if !word = None then
        problem 1
          "A grammar says what a name can be, or a text could not be parsed: \
           under `words:`, `name: a letter, then letters or digits`.";
      (match (!any_case, !word) with
      | Some (), Some ((w : word), v) ->
          let capital = ref false in
          for i = Char.code 'A' to Char.code 'Z' do
            let c = Char.chr i in
            if w.first c || Option.fold w.rest ~none:false ~some:(fun r -> r c)
            then capital := true
          done;
          if !capital then
            problem 1
              (sprintf
                 "With `in any case`, a name is read in small letters, so a \
                  capital in one would be lost. Say `small letters` where \
                  `name:` says %s."
                 (quoted v))
      | _ -> ());
      let skipped c = List.mem (One c) (Option.value !skip ~default:[]) in
      if not (skipped ' ' && skipped '\n') then
        problem 1
          "A grammar has `skip: spaces, line ends`, and more if need be. \
           Printing lays a text out with them, and parsing passes over them.";

      (* The parts: every heading, then every body. *)
      let heading i (n : Source.node) =
        let len = String.length n.text in
        if n.text.[len - 1] <> ':' then (
          problem n.line
            "A part begins with what it writes and a colon: `the type {t: \
             object type}:`.";
          None)
        else
          let written = String.trim (String.sub n.text 0 (len - 1)) in
          Option.bind (Document.sentence of_ ~problem n.line written)
            (fun (form, (slots : Metamodel.slot list)) ->
              let ok gives = Some { node = n; written; form; gives } in
              match (form, slots) with
              | [ Phrase.Text _ ], [] when i = 0 -> ok None
              | _ when i = 0 ->
                  problem n.line
                    "The first part writes the whole model, so it has no slot: \
                     `the schema:`.";
                  None
              | [ Phrase.Text p; Phrase.Slot _ ], [ s ]
                when Words.same p "the name of " |> not
                     && not (Metamodel.is_value of_ s.kind) ->
                  ok (Some (s.var, s.kind))
              | _ ->
                  problem n.line
                    "A part writes one thing, named at its end: `the type {t: \
                     object type}:`. (`the name of` is taken.)";
                  None)
      in
      let headings = List.mapi heading !text in
      let sound = List.for_all Option.is_some headings in
      let headings = List.filter_map Fun.id headings in
      List.iteri
        (fun i h ->
          if
            List.exists
              (fun o ->
                Words.same (Phrase.to_string o.form) (Phrase.to_string h.form)
                || List.hd o.form = List.hd h.form)
              (List.filteri (fun j _ -> j < i) headings)
          then
            problem h.node.line
              (sprintf "%s begins as another part does. Reword one."
                 (quoted h.written)))
        headings;
      if not sound then
        problem (List.hd !text).line
          "What the parts say was not read, because of problems in their first \
           lines.";

      (* A line's words, and the facts beneath it. *)
      let line scope at text (beneath : Source.node list) =
        let own_line = "on a line of its own:" in
        let own = Words.starts own_line text in
        let text = if own then Words.after own_line text else text in
        match read_items of_ headings scope text with
        | Error e ->
            problem at e;
            None
        | Ok (items, binds) ->
            if items = [] then problem at "This line writes nothing.";
            let before = List.length !problems in
            (* Facts that are said elsewhere can name what this line does not. *)
            let known = ref (scope @ binds) in
            let read_fact key (c : Source.node) v =
              match Condition.read of_ When !known c.line v with
              | Error e ->
                  problem c.line e;
                  None
              | Ok (w, scope) -> (
                  match w.body with
                  | Fact (i, args)
                    when List.for_all
                           (function
                             | Condition.Ref _ | Lit _ -> true
                             | Bind _ -> key = "where"
                             | _ -> false)
                           args ->
                      known := scope;
                      let args =
                        List.map
                          (function
                            | Condition.Bind v -> Condition.Ref v | a -> a)
                          args
                      in
                      Some { w with body = Fact (i, args) }
                  | _ ->
                      problem c.line
                        (if key = "where" then
                           "What a `where:` finds something by is a plain \
                            fact. A denial, a comparison, `some` and `only` \
                            belong in a transformation."
                         else
                           "A grammar runs both ways, so a condition is a \
                            plain fact that parsing can state, of things and \
                            values named before or on the line above. A \
                            denial, a comparison, `some`, `only` and new names \
                            belong in a transformation.");
                      None)
            in
            let facts key =
              List.filter_map
                (fun (c : Source.node) ->
                  match Words.key c.text with
                  | Some (k, v) when k = key && v <> "" -> read_fact key c v
                  | _ -> None)
                beneath
            in
            List.iter
              (fun (c : Source.node) ->
                leaf c;
                match Words.key c.text with
                | Some (("when" | "where"), v) when v <> "" -> ()
                | _ ->
                    problem c.line
                      (sprintf
                         "I don't understand %s here. Only `when:` and \
                          `where:` go under this line."
                         (quoted c.text)))
              beneath;
            let wheres = facts "where" in
            let whens = facts "when" in
            if List.length !problems = before then
              List.iter
                (fun (v, _) ->
                  if
                    not
                      (List.exists
                         (fun (w : Condition.t) ->
                           match w.body with
                           | Fact (_, args) -> List.mem (Condition.Ref v) args
                           | _ -> false)
                         (whens @ wheres))
                  then
                    problem at
                      (sprintf "No `when:` under this line finds {%s}." v))
                binds;
            Some { at; own; items; binds; whens; wheres }
      in
      (* How things are laid out, one after the other. *)
      let layout how =
        let own = ", on a line of its own" in
        let between how =
          let before = ", with " and after = " between" in
          if
            String.starts_with ~prefix:before how
            && String.ends_with ~suffix:after how
          then
            let k = String.length before in
            unquote
              (String.sub how k (String.length how - k - String.length after))
          else None
        in
        if how = "" then Some Joined
        else if how = own then Some (Own_line "")
        else if how = ", with a line end between" then Some (Lines 1)
        else if how = ", with a blank line between" then Some (Lines 2)
        else if String.starts_with ~prefix:own how then
          let k = String.length own in
          between (String.sub how k (String.length how - k))
          |> Option.map (fun s -> Own_line s)
        else Option.map (fun s -> Between s) (between how)
      in
      let each scope (n : Source.node) =
        let shape =
          "`each {f: field}`, then nothing, `, on a line of its own`, `, with \
           a line end between`, `, with a blank line between`, `, with \", \" \
           between` or `, on a line of its own, with \",\" between`, then a \
           colon and what to write. What is named again can be `, in any \
           order` before these"
        in
        let bad () =
          problem n.line (sprintf "I can't read this line. It is %s." shape);
          None
        in
        match cut_colon n.text with
        | None -> bad ()
        | Some (head, rest) -> (
            let head = Words.after "each " head in
            match String.index_opt head '}' with
            | Some j when head.[0] = '{' -> (
                let inside = String.sub head 1 (j - 1) in
                let how =
                  String.trim
                    (String.sub head (j + 1) (String.length head - j - 1))
                in
                let any = ", in any order" in
                let any_order = String.starts_with ~prefix:any how in
                let how =
                  if any_order then
                    let k = String.length any in
                    String.sub how k (String.length how - k)
                  else how
                in
                let var, k = Metamodel.cut_slot inside in
                let var = Option.value var ~default:k in
                match (layout how, Metamodel.kind_of of_ k) with
                | None, _ -> bad ()
                | _, None ->
                    problem n.line
                      (sprintf "%s is not a kind of thing in %s." (quoted k)
                         of_.name);
                    None
                | _ when Condition.find_var scope var <> None ->
                    problem n.line (Condition.clash var);
                    None
                | Some layout, Some kind ->
                    Option.map
                      (fun (l : line) ->
                        if
                          List.exists
                            (fun (_, k) -> not (Metamodel.is_value of_ k))
                            l.binds
                        then
                          problem n.line
                            "`each` names one thing. Name others in the part \
                             it writes.";
                        if l.own then
                          problem n.line
                            "How `each` is laid out goes before its colon: \
                             `each {f: field}, on a line of its own: ...`.";
                        if any_order && l.wheres = [] then
                          problem n.line
                            "`in any order` is for what is named again, by a \
                             `where:`. What is first written here gives the \
                             order.";
                        let known_by (w : Condition.t) =
                          mentions var w
                          && List.exists
                               (function
                                 | Value v | Quoted v | Single v | As_name v ->
                                     mentions v w
                                 | _ -> false)
                               l.items
                        in
                        let named =
                          List.mem (Name_of var) l.items
                          || List.exists known_by l.wheres
                        in
                        let by_place =
                          match l.wheres with
                          | [ { body = Fact (f, [ Ref a; Ref b ]); _ } ]
                            when (not named) && (List.nth of_.forms f).in_order
                                 && a = var && List.mem_assoc b scope ->
                              Some (f, b)
                          | _ -> None
                        in
                        let orders (w : Condition.t) =
                          match w.body with
                          | Fact (f, Ref a :: _) ->
                              a = var && (List.nth of_.forms f).in_order
                          | _ -> false
                        in
                        if any_order && List.exists orders (l.wheres @ l.whens)
                        then
                          problem n.line
                            (sprintf
                               "The %s keep their order, by a fact that is `in \
                                order`, so they cannot be `in any order`."
                               (Metamodel.plural of_ kind));
                        if l.wheres <> [] && (not named) && by_place = None then
                          problem n.line
                            (sprintf
                               "With `where:`, `each` names again what is \
                                written elsewhere. Write `the name of {%s}` \
                                here, or a value that a `where:` finds it by. \
                                Without these it goes by place: then its one \
                                `where:` is a fact `in order`, that puts {%s} \
                                in what was named before."
                               var var);
                        Each
                          { var; kind; any_order; by_place; layout; line = l })
                      (line (scope @ [ (var, kind) ]) n.line rest n.children))
            | _ -> bad ())
      in
      (* Several `each`, whose things can stand among each other. *)
      let mixed scope (n : Source.node) =
        let one (c : Source.node) =
          if not (Words.starts "each " c.text) then (
            problem c.line
              "Under `in any order:` there are lines that begin with `each`.";
            None)
          else
            let e = each scope c in
            (match e with
            | Some (Each { layout = l; line; _ }) ->
                if l <> Joined then
                  problem c.line
                    "How these are laid out is said once, for all of them: `in \
                     any order, with a blank line between:`.";
                if line.wheres <> [] then
                  problem c.line
                    "What is written under `in any order:` is written here \
                     first. What a `where:` finds, and so is named again, does \
                     not belong here."
            | _ -> ());
            e
        in
        if List.length n.children < 2 then
          problem n.line
            "`in any order:` has two or more lines under it that begin with \
             `each`.";
        let head = String.sub n.text 0 (String.length n.text - 1) in
        let eaches = List.filter_map one n.children in
        List.iteri
          (fun i e ->
            match e with
            | Each { kind; line; _ }
              when List.exists
                     (fun (w : Condition.t) ->
                       match w.body with
                       | Fact (f, _) -> List.mem f (Metamodel.orders of_ kind)
                       | _ -> false)
                     line.whens
                   && List.exists
                        (function Each o -> o.kind = kind | _ -> false)
                        (List.filteri (fun j _ -> j < i) eaches) ->
                problem line.at
                  (sprintf
                     "The %s keep their order, by a fact that is `in order`, \
                      so they stand under `in any order:` once."
                     (Metamodel.plural of_ kind))
            | _ -> ())
          eaches;
        match layout (Words.after "in any order" head) with
        | Some l -> Some (Mixed (l, eaches))
        | None ->
            problem n.line
              "I can't read this line. It is `in any order`, laid out as an \
               `each` is, and a colon: `in any order, with a blank line \
               between:`.";
            None
      in
      let body h =
        let scope = Option.to_list h.gives in
        let rec go = function
          | [] -> []
          | (n : Source.node) :: rest -> (
              let l v = line scope n.line v n.children in
              match Words.key n.text with
              | Some ("either", v) ->
                  let rec ors acc = function
                    | (o : Source.node) :: rest -> (
                        match Words.key o.text with
                        | Some ("or", v) ->
                            ors
                              ((o, line scope o.line v o.children) :: acc)
                              rest
                        | _ -> (List.rev acc, o :: rest))
                    | [] -> (List.rev acc, [])
                  in
                  let first = (n, l v) in
                  let others, rest = ors [] rest in
                  if others = [] then
                    problem n.line "`either:` has no `or:` after it.";
                  let lines = first :: others in
                  let last = List.length lines - 1 in
                  List.iteri
                    (fun i ((x : Source.node), _) ->
                      if i < last && x.children = [] then
                        problem x.line
                          "What comes after this is never reached: it has no \
                           `when:`, so it always holds.")
                    lines;
                  Either (List.filter_map snd lines) :: go rest
              | Some ("or", _) ->
                  problem n.line "`or:` follows `either:`.";
                  go rest
              | Some ("maybe", v) ->
                  let x = l v in
                  if n.children = [] then
                    problem n.line
                      "`maybe:` needs a `when:`, the fact that it says.";
                  Option.to_list (Option.map (fun x -> Maybe x) x) @ go rest
              | None when Words.same n.text "a blank line" ->
                  leaf n;
                  Blank :: go rest
              | _
                when Words.starts "in any order" n.text
                     && n.text.[String.length n.text - 1] = ':' ->
                  Option.to_list (mixed scope n) @ go rest
              | _ when Words.starts "each " n.text ->
                  Option.to_list (each scope n) @ go rest
              | _ ->
                  Option.to_list (Option.map (fun x -> Write x) (l n.text))
                  @ go rest)
        in
        if h.node.children = [] then problem h.node.line "This part is empty.";
        {
          at = h.node.line;
          heading = h.written;
          phrase = h.form;
          slot = h.gives;
          body = go h.node.children;
        }
      in
      let parts = if sound then List.map body headings else [] in

      (* A text says the whole model: every kind, name and fact has a place. *)
      let lines_of p =
        List.concat_map
          (function
            | Write l | Maybe l -> [ l ]
            | Each e -> [ e.line ]
            | Either ls -> ls
            | Blank | Mixed _ -> [])
          (flat p.body)
      in
      let mentions p =
        List.concat_map
          (fun (l : line) ->
            List.filter_map
              (function Part (i, _) -> Some i | _ -> None)
              l.items)
          (lines_of p)
      in
      let writes_name v =
        List.exists (fun (l : line) -> List.mem (Name_of v) l.items)
      in
      (match !in_quotes with
      | Some (at, _)
        when List.exists
               (fun p ->
                 List.exists
                   (fun (l : line) -> List.mem (Fixed "\"") l.items)
                   (lines_of p))
               parts ->
          problem at
            "With `or in double quotes`, a name can be in them wherever it \
             stands. Take this out, or `in double quotes` after `the name of`."
      | _ -> ());
      if !problems = [] then (
        let nth = List.nth parts in
        (* A part that comes round to itself must end. In printing it does if
           each turn goes down one fact that has no circles; in parsing, if each
           turn takes something from the text. *)
        let steps =
          List.concat
            (List.mapi
               (fun i p ->
                 let own = Option.map fst p.slot in
                 let of_line down (l : line) =
                   List.filter_map
                     (function Part (j, v) -> Some (i, j, down v) | _ -> None)
                     l.items
                 in
                 List.concat_map
                   (function
                     | Write l | Maybe l -> of_line (fun _ -> `Same) l
                     | Either ls ->
                         List.concat_map (of_line (fun _ -> `Same)) ls
                     | Blank | Mixed _ -> []
                     | Each { var; line = l; _ } ->
                         let down v =
                           if v <> var then `Same
                           else
                             List.find_map
                               (fun (w : Condition.t) ->
                                 match w.body with
                                 | Fact (f, [ Ref a; Ref b ])
                                   when (List.nth of_.forms f).no_circles ->
                                     if a = var && Some b = own then
                                       Some (`Down (f, true))
                                     else if b = var && Some a = own then
                                       Some (`Down (f, false))
                                     else None
                                 | _ -> None)
                               l.whens
                             |> Option.value ~default:`Other
                         in
                         of_line down l)
                   (flat p.body))
               parts)
        in
        let rec reaches seen steps i j =
          List.exists
            (fun (a, b, _) ->
              a = i
              && (b = j
                 || ((not (List.mem b seen)) && reaches (b :: seen) steps b j)))
            steps
        in
        let round i =
          List.filter
            (fun (a, b, _) ->
              (a = i || reaches [] steps i a) && (b = i || reaches [] steps b i))
            steps
        in
        (* What can fit without taking anything from the text. *)
        let rec takes_line seen (l : line) =
          List.exists
            (function
              | Part (j, _) -> (not (List.mem j seen)) && takes (j :: seen) j
              | Fixed s -> String.trim s <> ""
              | _ -> true)
            l.items
        and takes seen i =
          List.exists
            (function
              | Write l -> takes_line seen l
              | Either ls -> List.for_all (takes_line seen) ls
              | Maybe _ | Each _ | Blank | Mixed _ -> false)
            (nth i).body
        in
        let first =
          let rec items i = function
            | Part (j, _) :: rest ->
                (i, j, ()) :: (if takes [ j ] j then [] else items i rest)
            | Fixed s :: rest when String.trim s = "" -> items i rest
            | _ -> []
          in
          let rec pieces i = function
            | [] -> []
            | p :: rest ->
                let ls =
                  match p with
                  | Write l | Maybe l -> [ l ]
                  | Each e -> [ e.line ]
                  | Either ls -> ls
                  | Blank | Mixed _ -> []
                in
                List.concat_map (fun (l : line) -> items i l.items) ls
                @
                let stops =
                  match p with
                  | Write l -> takes_line [] l
                  | Either ls -> List.for_all (takes_line []) ls
                  | Maybe _ | Each _ | Blank | Mixed _ -> false
                in
                if stops then [] else pieces i rest
          in
          List.concat (List.mapi (fun i p -> pieces i (flat p.body)) parts)
        in
        List.iteri
          (fun i p ->
            (if reaches [] steps i i then
               let mine = round i in
               let level = List.filter (fun (_, _, d) -> d = `Same) mine in
               let downs =
                 List.filter_map
                   (fun (_, _, d) -> if d = `Same then None else Some d)
                   mine
                 |> List.sort_uniq compare
               in
               match downs with
               | [ `Down _ ] when not (reaches [] level i i) ->
                   if reaches [] first i i then
                     problem p.at
                       (sprintf
                          "%s begins with itself, so parsing would never get \
                           past it. Write something before it."
                          (quoted p.heading))
               | _ ->
                   problem p.at
                     (sprintf
                        "%s comes round to itself, and printing might never \
                         end. Each turn has to pass one `each {x: ...}` whose \
                         `when:` is a fact with `no circles`, from {x} to what \
                         the part writes, and the same one every time."
                        (quoted p.heading)));
            if
              i > 0
              && not (List.exists (fun p -> List.mem i (mentions p)) parts)
            then
              problem p.at
                (sprintf "Nothing writes %s. Mention it, or take it out."
                   (quoted p.heading));
            List.iter
              (function
                | Each { var; line; kind; _ } when line.wheres = [] ->
                    let named =
                      writes_name var [ line ]
                      || List.exists
                           (function
                             | Part (i, v) when v = var -> (
                                 let p = nth i in
                                 match p.slot with
                                 | Some (v, _) -> writes_name v (lines_of p)
                                 | None -> false)
                             | _ -> false)
                           line.items
                    in
                    if not (named || Metamodel.nameless of_ kind) then
                      problem line.at
                        (sprintf
                           "The name of each %s is not written, so parsing \
                            would lose it."
                           kind)
                | _ -> ())
              (flat p.body))
          parts;
        List.iter
          (fun (k : Metamodel.kind) ->
            if
              not
                (List.exists
                   (fun p ->
                     List.exists
                       (function
                         | Each e -> e.kind = k.singular && e.line.wheres = []
                         | _ -> false)
                       (flat p.body))
                   parts)
            then
              problem (List.hd !text).line
                (sprintf "No `each` writes the %s of %s." k.plural of_.name))
          of_.kinds;
        List.iteri
          (fun i (f : Metamodel.form) ->
            if
              not
                (List.exists
                   (fun p ->
                     List.exists
                       (fun (l : line) ->
                         List.exists
                           (fun (w : Condition.t) ->
                             match w.body with
                             | Fact (j, _) -> i = j
                             | _ -> false)
                           l.whens)
                       (lines_of p))
                   parts)
            then
              problem (List.hd !text).line
                (sprintf
                   "Nothing says `%s`, so a text could not say it and parsing \
                    would lose it."
                   f.written))
          of_.forms;
        (* A name is found by facts that are themselves settled before it. *)
        (* What stands beside a name that is written again: the parts for the
           same thing, and those that they write. *)
        let beside = Hashtbl.create 8 in
        let rec add i =
          if Hashtbl.mem beside i then []
          else (
            Hashtbl.add beside i ();
            i :: List.concat_map add (mentions (nth i)))
        in
        let besides (l : line) var =
          Hashtbl.reset beside;
          List.concat_map
            (function Part (i, v) when v = var -> add i | _ -> [])
            l.items
        in
        let again =
          List.concat_map
            (fun p ->
              List.filter_map
                (function
                  | Each { var; line; by_place = None; _ }
                    when line.wheres <> [] ->
                      Some (line, besides line var)
                  | _ -> None)
                (flat p.body))
            parts
        in
        List.concat_map snd again |> List.sort_uniq compare
        |> List.iter (fun i ->
            let p = nth i in
            let plain (l : line) =
              l.wheres = []
              && not
                   (List.exists
                      (function
                        | Name_of x -> Some x = Option.map fst p.slot
                        | _ -> false)
                      l.items)
            in
            if
              List.exists (function Each _ -> true | _ -> false) (flat p.body)
              || not (List.for_all plain (lines_of p))
            then
              problem p.at
                (sprintf
                   "%s stands beside a name that is written again, so it does \
                    not write that name too, and has no `each` and no \
                    `where:`."
                   (quoted p.heading)));
        let forms ws =
          List.filter_map
            (fun (w : Condition.t) ->
              match w.body with Fact (i, _) -> Some i | _ -> None)
            ws
        in
        (* What a line says, with what is said beside its name. *)
        let says (l : line) =
          forms l.whens
          @
          match List.find_opt (fun (x, _) -> x == l) again with
          | Some (_, is) ->
              List.concat_map
                (fun i ->
                  List.concat_map
                    (fun (l : line) -> forms l.whens)
                    (lines_of (nth i)))
                is
          | None -> []
        in
        let rests =
          List.concat_map
            (fun (l : line) ->
              List.concat_map
                (fun i -> List.map (fun j -> (i, j, ())) (forms l.wheres))
                (says l))
            (List.concat_map lines_of parts)
        in
        List.iter
          (fun (l : line) ->
            match
              List.find_opt
                (fun i ->
                  List.exists
                    (fun j -> j = i || reaches [] rests j i)
                    (forms l.wheres))
                (says l)
            with
            | Some i ->
                problem l.at
                  (sprintf
                     "What this line says, `%s`, is needed to find what it \
                      names. A `where:` is a fact that can be known before."
                     (List.nth of_.forms i).written)
            | None -> ())
          (List.concat_map lines_of parts));
      Ok
        {
          grammar =
            {
              name = Option.value !name ~default:"";
              about = Option.value !about ~default:"";
              of_;
              word =
                Option.fold !word
                  ~none:{ first = (fun _ -> false); rest = None }
                  ~some:fst;
              word_written = Option.fold !word ~none:"" ~some:snd;
              any_case = !any_case <> None;
              in_quotes = Option.fold !in_quotes ~none:Never ~some:snd;
              reserved =
                List.map
                  (if !any_case <> None then Words.lower else Fun.id)
                  (Option.value !reserved ~default:[]);
              skip = Option.value !skip ~default:[];
              parts;
            };
          problems = !problems;
        }
