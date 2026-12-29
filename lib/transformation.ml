(** A transformation: a function from the models of one metamodel to the models
    of another, read from its document, NAME.transform, and checked against
    both. Nothing is run here.

    Conditions speak of the input and the choices, never of the output. To read
    them, the choices are added to the input metamodel as more forms of fact. *)

type choice = { form : Metamodel.form; defaults : default list }

and default = { line : int; value : string; whens : Condition.t list }
(** The value of the choice's limited slot. The first default whose conditions
    hold is taken. *)

type definition = { fact : Metamodel.form; follows : Condition.t list }
(** A fact that holds when its conditions do. They use the input, the choices
    and the definitions before it. *)

(** What fills a slot of a statement about the output. *)
type term =
  | It  (** the thing the rule makes *)
  | Made of int * string list
      (** what another rule makes, by its place, of the things so named *)
  | Value of string  (** as written *)
  | Held of string  (** a value found by a condition *)
  | Name_of of string * string  (** a name and its kind *)
  | Joined of term list  (** texts, with nothing between them *)

type naming = {
  line : int;
  name : term;
  style : Style.t option;
  whens : Condition.t list;
}

type statement = {
  line : int;
  text : string;
  form : int;  (** by its place in the output metamodel *)
  terms : term list;
  whens : Condition.t list;
}

type rule = {
  line : int;
  heading : string;  (** as written, without the kind it makes *)
  phrase : Phrase.t;  (** each slot holding its kind *)
  slots : Metamodel.slot list;
  makes : string;
  about : string;
  whens : Condition.t list;
  named : naming list;  (** the first whose conditions hold *)
  says : statement list;
}

type t = {
  name : string;
  about : string;
  from : Metamodel.t;
  to_ : Metamodel.t;
  matching : Metamodel.t;
      (** what conditions are read against: [from], then the choices, then the
          definitions *)
  choices : choice list;
  defines : definition list;
  requires : Rule.t list;
  rules : rule list;
}

type checked = {
  transformation : t;
  problems : (int * string) list;
  suggestions : (int * string) list;
}

let sprintf = Printf.sprintf
let quoted = Words.quoted
let braced v = "{" ^ v ^ "}"

(** The names of the metamodels, before anything else is read, and the line that
    names those of the input. *)
let metamodels_named text : (int * Pair.input * string, int * string) result =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes -> (
      let find key =
        List.find_map
          (fun (n : Source.node) ->
            match Words.key n.text with
            | Some (k, v) when k = key && v <> "" -> Some v
            | _ -> None)
          nodes
      in
      match (Pair.read "from" nodes, find "to") with
      | Some (Error e), _ -> Error e
      | Some (Ok (line, f)), Some t -> Ok (line, f, t)
      | None, _ ->
          Error (1, "A transformation names its input metamodel: `from: NAME`.")
      | _, None ->
          Error (1, "A transformation names its output metamodel: `to: NAME`."))

(** {1 Statements about the output} *)

type heading = {
  node : Source.node;
  written : string;
  parts : Phrase.t;
  given : Metamodel.slot list;
  kind : string;
}
(** The first line of a rule. All are read before any rule's body, so that a
    rule can mention any other. *)

(** What is written in a slot of a statement, before its names are looked up. *)
type raw =
  | R_it
  | R_made of int * string list  (** what is between each pair of braces *)
  | R_value of string
  | R_held of string
  | R_name of string
  | R_joined of raw list

(** What is between the braces that open at [at], and where they end. *)
let braces_at text at =
  if at < String.length text && text.[at] = '{' then
    Option.map
      (fun j -> (String.trim (String.sub text (at + 1) (j - at - 1)), j + 1))
      (String.index_from_opt text at '}')
  else None

let name_of = "the name of "

(** Every way to read a text at [at], and where it ends: one piece, or several
    that follow each other. *)
let rec texts text at : (raw list * int) list =
  let len = String.length text in
  let piece =
    if Phrase.has_at ~lower:(Words.lower text) ~at name_of then
      Option.map
        (fun (v, j) -> (R_name v, j))
        (braces_at text (at + String.length name_of))
    else
      match (braces_at text at, Value.scan_text text at) with
      | Some (v, j), _ -> Some (R_held v, j)
      | None, Some j -> Some (R_value (String.sub text at (j - at)), j)
      | None, None -> None
  in
  match piece with
  | None -> []
  | Some (r, stop) ->
      let next = if stop < len && text.[stop] = ' ' then stop + 1 else stop in
      ([ r ], stop) :: List.map (fun (rs, j) -> (r :: rs, j)) (texts text next)

(** Every way to read what fills a slot of [kind] at [at], and where it ends. *)
let fillings (to_ : Metamodel.t) headings kind text at : (raw * int) list =
  let lower = Words.lower text and len = String.length text in
  let here = Phrase.has_at ~lower ~at in
  let it =
    if here "it" && (at + 2 = len || text.[at + 2] = ' ') then
      [ (R_it, at + 2) ]
    else []
  in
  let held =
    match braces_at text at with Some (v, j) -> [ (R_held v, j) ] | None -> []
  in
  let named =
    if here name_of then
      match braces_at text (at + String.length name_of) with
      | Some (v, j) -> [ (R_name v, j) ]
      | None -> []
    else []
  in
  let value =
    match (Metamodel.words_of to_ kind, Value.scan kind) with
    | Some ws, _ ->
        List.filter_map
          (fun w ->
            if here w then Some (R_value w, at + String.length w) else None)
          ws
    | None, Some scan -> (
        match scan text at with
        | Some stop ->
            let w = String.sub text at (stop - at) in
            let w = if kind = "number" then Value.canon_number w else w in
            [ (R_value w, stop) ]
        | None -> [])
    | None, None -> []
  in
  let made =
    List.mapi
      (fun i h ->
        let rec go parts at acc =
          match parts with
          | [] -> Some (R_made (i, List.rev acc), at)
          | Phrase.Text p :: rest ->
              if Phrase.has_at ~lower ~at p then
                go rest (at + String.length p) acc
              else None
          | Phrase.Slot _ :: rest ->
              Option.bind (braces_at text at) (fun (v, j) ->
                  go rest j (v :: acc))
        in
        go h.parts at [])
      headings
    |> List.filter_map Fun.id
  in
  if kind = "text" then
    it
    @ List.map
        (function [ r ], j -> (r, j) | rs, j -> (R_joined rs, j))
        (texts text at)
    @ made
  else it @ held @ named @ value @ made

(** Every way a text fits a sentence of the output metamodel. *)
let fits to_ headings (phrase : Phrase.t) text : raw list list =
  let len = String.length text and lower = Words.lower text in
  let rec go parts at =
    match parts with
    | [] -> if at = len then [ [] ] else []
    | Phrase.Text p :: rest ->
        if Phrase.has_at ~lower ~at p then go rest (at + String.length p)
        else []
    | Phrase.Slot k :: rest ->
        List.concat_map
          (fun (r, stop) -> List.map (fun rs -> r :: rs) (go rest stop))
          (fillings to_ headings k text at)
  in
  go phrase 0

let names_here scope =
  if scope = [] then "Nothing has a name here yet."
  else
    sprintf "The names here are: %s."
      (String.concat ", " (List.map (fun (v, _) -> braced v) scope))

(** A name given by the heading or a condition, with its kind. *)
let look scope inside =
  match Condition.find_var scope inside with
  | Some found -> Ok found
  | None ->
      Error
        (match Metamodel.cut_slot inside with
        | Some v, _ ->
            sprintf
              "{%s} gives a name, and names are given in the heading or under \
               `when:`. Name it there, and write {%s} here."
              inside v
        | None, _ ->
            sprintf "Nothing here is called {%s}. %s" inside (names_here scope))

let rules_make headings kind =
  match List.filter (fun h -> h.kind = kind) headings with
  | [] -> sprintf "No rule makes a %s." kind
  | hs ->
      sprintf "The rules that make a %s: %s." kind
        (String.concat "; " (List.map (fun h -> "`" ^ h.written ^ "`") hs))

(** One slot of a statement, its names looked up and its kind checked. *)
let rec term (from : Metamodel.t) (to_ : Metamodel.t) headings ~makes scope kind
    raw : (term, string) result =
  let ( let* ) = Result.bind in
  let value = Metamodel.is_value to_ kind in
  let wrong what =
    Error (sprintf "%s stands where the fact has a %s." what kind)
  in
  match raw with
  | R_value w -> Ok (Value w)
  | R_joined rs ->
      let* ts =
        List.fold_left
          (fun acc r ->
            let* ts = acc in
            let* t = term from to_ headings ~makes scope "text" r in
            Ok (t :: ts))
          (Ok []) rs
      in
      Ok (Joined (List.rev ts))
  | R_it ->
      if makes = kind then Ok It else wrong (sprintf "\"it\", a %s," makes)
  | R_name v -> (
      let* v, k = look scope v in
      match Metamodel.no_name from v k with
      | Some why -> Error why
      | None ->
          if kind <> "text" then wrong (sprintf "the name of {%s}, a text," v)
          else Ok (Name_of (v, k)))
  | R_held v ->
      let* v, k = look scope v in
      let input = Metamodel.kind_of from k <> None in
      if input && not value then
        Error
          (sprintf
             "{%s} is a %s of the input, and the output is made of what rules \
              make. %s"
             v k (rules_make headings kind))
      else if input || k <> kind then wrong (sprintf "{%s}, a %s," v k)
      else Ok (Held v)
  | R_made (i, vs) ->
      let h = List.nth headings i in
      let rec go vs (slots : Metamodel.slot list) acc =
        match (vs, slots) with
        | v :: vs, s :: slots ->
            let* v, k = look scope v in
            if k <> s.kind then
              Error
                (sprintf "`%s` is made of a %s, and {%s} is a %s." h.written
                   s.kind v k)
            else go vs slots (v :: acc)
        | _ -> Ok (List.rev acc)
      in
      let* args = go vs h.given [] in
      if h.kind <> kind then wrong (sprintf "`%s`, a %s," h.written h.kind)
      else Ok (Made (i, args))

(** Why a text fits no sentence: the slot that is wrong in the nearest one, or
    the sentences like it. *)
let no_fit (to_ : Metamodel.t) headings text =
  let filled kind s =
    List.exists
      (fun (_, stop) -> stop = String.length s)
      (fillings to_ headings kind s 0)
  in
  let denied =
    Words.starts Condition.outer_denial text
    || List.exists
         (fun (f : Metamodel.form) ->
           match f.no with
           | Some no -> Phrase.match_loose no text <> None
           | None -> false)
         to_.forms
  in
  let loose =
    List.find_map
      (fun (f : Metamodel.form) ->
        Option.bind
          (Phrase.match_loose f.yes text)
          (List.find_opt (fun (k, s) -> not (filled k s))))
      to_.forms
  in
  if denied then
    "This denies a fact. What no rule says is not so: leave the line out."
  else
    match loose with
    | Some (k, s) when Metamodel.is_value to_ k ->
        sprintf "%s is not a %s. %s" (quoted s) k (Metamodel.how_written to_ k)
    | Some (k, s) ->
        sprintf "%s is not a %s that a rule makes. %s" (quoted s) k
          (rules_make headings k)
    | None ->
        let near = Condition.closest to_ text in
        sprintf "This is not a fact of %s.%s" to_.name
          (if near = [] then ""
           else " Closest: " ^ String.concat "; " near ^ ".")

let read_statement from to_ headings ~makes scope text :
    (int * term list, string) result =
  let readings =
    List.concat
      (List.mapi
         (fun i (f : Metamodel.form) ->
           List.map
             (fun raws ->
               let rec go (slots : Metamodel.slot list) raws acc =
                 match (slots, raws) with
                 | s :: slots, r :: raws ->
                     Result.bind (term from to_ headings ~makes scope s.kind r)
                       (fun t -> go slots raws (t :: acc))
                 | _ -> Ok (i, List.rev acc)
               in
               go f.slots raws [])
             (fits to_ headings f.yes text))
         to_.forms)
  in
  match List.sort_uniq compare (List.filter_map Result.to_option readings) with
  | [ (_, terms) ] when not (List.mem It terms) ->
      Error
        "A rule speaks of what it makes. Say this of \"it\", or move the line \
         to the rule that makes the thing it speaks of."
  | [ r ] -> Ok r
  | _ :: _ :: _ ->
      Error
        "This can be read in more than one way, and nothing is chosen between \
         them."
  | [] -> (
      match
        List.find_map (function Error e -> Some e | Ok _ -> None) readings
      with
      | Some e -> Error e
      | None -> Error (no_fit to_ headings text))

let read_name (from : Metamodel.t) scope text : (term, string) result =
  let piece = function
    | R_value w -> Ok (Value w)
    | R_held v ->
        Result.bind (look scope v) (fun (v, k) ->
            if k = "text" then Ok (Held v)
            else if Metamodel.no_name from v k = None then
              Error
                (sprintf "{%s} is a %s, not a text. Write `the name of {%s}`." v
                   k v)
            else Error (sprintf "{%s} is a %s, not a text." v k))
    | R_name v ->
        Result.bind (look scope v) (fun (v, k) ->
            match Metamodel.no_name from v k with
            | Some why -> Error why
            | None -> Ok (Name_of (v, k)))
    | _ -> assert false
  in
  match
    List.find_opt (fun (_, stop) -> stop = String.length text) (texts text 0)
  with
  | Some ([ r ], _) -> piece r
  | Some (rs, _) ->
      List.fold_left
        (fun acc r ->
          Result.bind acc (fun ts -> Result.map (fun t -> ts @ [ t ]) (piece r)))
        (Ok []) rs
      |> Result.map (fun ts -> Joined ts)
  | None ->
      Error
        "This is not a name. A name is a text in double quotes, `the name of \
         {k}`, a text found under `when:`, as {n}, or several of these one \
         after another. It can end with a style: `in camelCase`, `in \
         PascalCase` or `in snake_case`."

(** {1 The document} *)

(** A rule's first line, cut at its last colon outside braces. *)
let cut_heading s =
  let depth = ref 0 and at = ref None in
  String.iteri
    (fun i c ->
      match c with
      | '{' -> incr depth
      | '}' -> decr depth
      | ':' when !depth = 0 -> at := Some i
      | _ -> ())
    s;
  Option.map
    (fun i ->
      ( String.trim (String.sub s 0 i),
        String.trim (String.sub s (i + 1) (String.length s - i - 1)) ))
    !at

let without_article s =
  if Words.starts "a " s then Words.after "a " s
  else if Words.starts "an " s then Words.after "an " s
  else s

let read ~(from : Metamodel.t) ~(to_ : Metamodel.t) text :
    (checked, int * string) result =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes ->
      let problems = ref [] and suggestions = ref [] in
      let problem line s = problems := !problems @ [ (line, s) ] in
      let suggest line s = suggestions := !suggestions @ [ (line, s) ] in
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
      let name = ref None and about = ref None in
      let from_ = ref None and to_name = ref None in
      let values = ref [] and choices = ref [] and defines = ref [] in
      let requires = ref [] and rules = ref [] in
      List.iter
        (fun (n : Source.node) ->
          match Words.key n.text with
          | Some ("transformation", v) when v <> "" ->
              leaf n;
              once n.line "transformation" name v
          | Some ("about", v) ->
              leaf n;
              once n.line "about" about v
          | Some ("from", v) when v <> "" ->
              leaf n;
              once n.line "from" from_ v
          | Some ("from", "") when n.children <> [] ->
              once n.line "from" from_ "two"
          | Some ("to", v) when v <> "" ->
              leaf n;
              once n.line "to" to_name v
          | Some ("values", "") ->
              List.iter (Document.read_value ~problem values) n.children
          | Some ("choices", "") -> choices := !choices @ n.children
          | Some ("defines", "") -> defines := !defines @ n.children
          | Some ("requires", "") -> requires := !requires @ n.children
          | Some ("rules", "") -> rules := !rules @ n.children
          | Some
              ( (("values" | "choices" | "defines" | "requires" | "rules") as k),
                _ ) ->
              problem n.line
                (sprintf "Each goes on its own line, indented under `%s:`." k)
          | _ ->
              problem n.line
                (sprintf
                   "I don't understand %s at the top of a transformation. The \
                    top can hold: `transformation:`, `about:`, `from:`, `to:`, \
                    `values:`, `choices:`, `defines:`, `requires:`, `rules:`."
                   (quoted n.text)))
        nodes;
      if !name = None then
        problem 1
          "A transformation starts with its name: `transformation: NAME`.";
      if !rules = [] then
        problem 1
          "A transformation has `rules:`. Without them it makes nothing.";
      List.iter
        (fun (k, _) ->
          if
            Metamodel.kind_of from k <> None
            || List.exists (fun (v, _) -> Words.same v k) from.values
          then
            problem 1
              (sprintf
                 "%s names a kind of value here, and is a kind of %s already. \
                  Rename it."
                 (quoted k) from.name))
        !values;
      let base = { from with values = from.values @ !values } in

      (* Choices. *)
      let is_default (c : Source.node) =
        match Words.key c.text with Some ("default", _) -> true | _ -> false
      in
      let read_form =
        Document.form_reader ~what:"choice" ~also:", `default:`" base ~problem
          ~suggest
      in
      let shape (f : Metamodel.form) = Words.lower (Phrase.to_string f.yes) in
      (* The conditions under a line, and the names known after them. *)
      let conditions m scope (cs : Source.node list) =
        List.fold_left
          (fun (whens, scope) (c : Source.node) ->
            leaf c;
            match Words.key c.text with
            | Some ("when", v) when v <> "" -> (
                match Condition.read m When scope c.line v with
                | Ok (w, scope) -> (whens @ [ w ], scope)
                | Error e ->
                    problem c.line e;
                    (whens, scope))
            | _ ->
                problem c.line
                  (sprintf
                     "I don't understand %s here. Only `when:` goes under this \
                      line."
                     (quoted c.text));
                (whens, scope))
          ([], scope) cs
      in
      let unreachable line what =
        problem line
          (sprintf
             "This is never reached: the `%s:` before it has no `when:`, so it \
              always holds."
             what)
      in
      let choice (n : Source.node) =
        let defaults, others = List.partition is_default n.children in
        match read_form { n with children = others } with
        | None -> None
        | Some form ->
            if List.exists (fun f -> shape f = shape form) from.forms then
              problem n.line
                (sprintf "%s reads the same as a fact of %s. Reword it."
                   (quoted n.text) from.name);
            let read_default at (d : Source.node) =
              let slot : Metamodel.slot = List.nth form.slots at in
              let scope =
                List.filteri (fun i _ -> i <> at) form.slots
                |> List.map (fun (s : Metamodel.slot) -> (s.var, s.kind))
              in
              (* Defaults settle the choices, so they speak of the input only. *)
              let whens, _ = conditions from scope d.children in
              let v =
                match Words.key d.text with Some (_, v) -> v | None -> ""
              in
              let value =
                match
                  (Metamodel.words_of base slot.kind, Value.scan slot.kind)
                with
                | Some ws, _ -> List.find_opt (Words.same v) ws
                | None, Some scan when scan v 0 = Some (String.length v) ->
                    Some v
                | _ -> None
              in
              match value with
              | Some value -> Some { line = d.line; value; whens }
              | None ->
                  problem d.line
                    (sprintf "%s is not a %s. %s" (quoted v) slot.kind
                       (Metamodel.how_written base slot.kind));
                  None
            in
            let read_defaults () =
              let limited =
                List.filter
                  (fun (_, i) ->
                    Metamodel.is_value base
                      (List.nth form.slots i : Metamodel.slot).kind)
                  form.limits
              in
              match (defaults, limited) with
              | [], _ -> []
              | d :: _, [ (_, at) ]
                when List.exists
                       (fun (i, (s : Metamodel.slot)) ->
                         i <> at && Metamodel.is_value base s.kind)
                       (List.mapi (fun i s -> (i, s)) form.slots) ->
                  problem d.line
                    "`default:` is worked out for each thing in the other \
                     slots, and one of them holds a value.";
                  []
              | _, [ (_, at) ] ->
                  ignore
                    (List.fold_left
                       (fun always (d : Source.node) ->
                         if always then unreachable d.line "default";
                         always || d.children = [])
                       false defaults);
                  List.filter_map (read_default at) defaults
              | d :: _, _ ->
                  problem d.line
                    "`default:` fills the slot that has `at most one` or \
                     `exactly one`. It needs one such slot, for a kind of \
                     value.";
                  []
            in
            Some { form; defaults = read_defaults () }
      in
      let choices = List.filter_map choice !choices in
      let chosen =
        {
          base with
          forms = from.forms @ List.map (fun (c : choice) -> c.form) choices;
        }
      in

      (* Definitions: every fact, then the conditions of each. *)
      let is_when (c : Source.node) =
        match Words.key c.text with Some ("when", _) -> true | _ -> false
      in
      let read_fact =
        Document.form_reader ~what:"definition" ~also:", `when:`" base ~problem
          ~suggest
      in
      let define (n : Source.node) =
        let whens, others = List.partition is_when n.children in
        let before = List.length !problems in
        match read_fact { n with children = others } with
        | None -> None
        | Some fact ->
            if List.exists (fun f -> shape f = shape fact) chosen.forms then
              problem n.line
                (sprintf
                   "%s reads the same as a fact of %s or a choice. Reword it."
                   (quoted n.text) from.name);
            if fact.limits <> [] then
              problem n.line
                "A definition has no limit: it holds when its conditions do. \
                 Put what must be so under `requires:`.";
            List.iteri
              (fun i (s : Metamodel.slot) ->
                if Metamodel.is_value base s.kind then
                  problem n.line
                    (sprintf
                       "{%s} is a kind of value. A definition is worked out \
                        for each thing of the input, or each few of them."
                       s.var);
                if
                  List.exists
                    (fun (o : Metamodel.slot) -> Words.same o.var s.var)
                    (List.filteri (fun j _ -> j < i) fact.slots)
                then problem n.line (Condition.clash s.var))
              fact.slots;
            if whens = [] then
              problem n.line
                (sprintf "%s does not say when it holds. Add `when:`."
                   (quoted n.text));
            if List.length !problems > before then None else Some (fact, whens)
      in
      let chosen_ok = !problems = [] in
      let facts = if chosen_ok then List.filter_map define !defines else [] in
      let defined_ok = !problems = [] in
      let upto i =
        {
          chosen with
          forms =
            chosen.forms @ List.filteri (fun j _ -> j < i) (List.map fst facts);
        }
      in
      let matching = upto (List.length facts) in
      let follows i ((fact : Metamodel.form), whens) =
        let scope =
          List.map (fun (s : Metamodel.slot) -> (s.var, s.kind)) fact.slots
        in
        (* What only the whole list of definitions can read comes too early. *)
        let early scope (c : Source.node) =
          match Words.key c.text with
          | Some (_, v) ->
              Result.is_error (Condition.read (upto i) When scope c.line v)
              && Result.is_ok (Condition.read matching When scope c.line v)
          | None -> false
        in
        let follows, _ =
          List.fold_left
            (fun (ws, scope) c ->
              if early scope c then (
                problem c.line
                  "A definition uses only those above it, and not itself.";
                (ws, scope))
              else
                let w, scope = conditions (upto i) scope [ c ] in
                (ws @ w, scope))
            ([], scope) whens
        in
        { fact; follows }
      in
      let definitions = if defined_ok then List.mapi follows facts else [] in

      (* The rest speaks of the choices. If they could not be read, every line
         that does would be a problem too, so it waits. *)
      let settled = !problems = [] in
      if not settled then
        Option.iter
          (fun (n : Source.node) ->
            problem n.line
              "This and what follows were not read, because of the problems \
               above.")
          (match (if chosen_ok then [] else !defines) @ !requires @ !rules with
          | n :: _ -> Some n
          | [] -> None);

      let twice what (ns : Source.node list) =
        List.iteri
          (fun i (n : Source.node) ->
            if
              List.exists
                (fun (o : Source.node) -> Words.same o.text n.text)
                (List.filteri (fun j _ -> j < i) ns)
            then
              problem n.line
                (sprintf "Two %s are called %s." what (quoted n.text)))
          ns
      in
      let read_requires () =
        twice "requirements" !requires;
        List.filter_map (Rule.read matching ~problem) !requires
      in

      (* Rules: every heading, then every body. *)
      let heading (n : Source.node) =
        match cut_heading n.text with
        | None ->
            problem n.line
              (sprintf
                 "I can't read %s as a rule. A rule begins with what it makes \
                  and the kind of that: `the record of {k: kind}: a record \
                  type`."
                 (quoted n.text));
            None
        | Some (written, makes) -> (
            let kind = Metamodel.kind_of to_ (without_article makes) in
            if kind = None then
              problem n.line
                (sprintf "%s makes %s, which is not a kind of thing in %s (%s)."
                   (quoted written) (quoted makes) to_.name
                   (String.concat ", "
                      (List.map
                         (fun (k : Metamodel.kind) -> k.singular)
                         to_.kinds)));
            match (Document.sentence from ~problem n.line written, kind) with
            | Some (parts, given), Some kind ->
                let ok = ref true in
                let fail s =
                  ok := false;
                  problem n.line s
                in
                List.iteri
                  (fun i (s : Metamodel.slot) ->
                    if Metamodel.is_value from s.kind then
                      fail
                        (sprintf
                           "{%s} is a kind of value. A rule makes one thing \
                            for each thing of the input, or each few of them: \
                            find values under `when:`."
                           s.var);
                    if
                      List.exists
                        (fun (o : Metamodel.slot) -> Words.same o.var s.var)
                        (List.filteri (fun j _ -> j < i) given)
                    then fail (Condition.clash s.var))
                  given;
                if
                  not
                    (List.exists
                       (function
                         | Phrase.Text t -> String.trim t <> "" | _ -> false)
                       parts)
                then
                  fail
                    "A rule's first line needs words of its own, to tell what \
                     it makes from what other rules make.";
                if Words.same written "it" then
                  fail "\"it\" is what a rule calls the thing it makes.";
                if !ok then Some { node = n; written; parts; given; kind }
                else None
            | _ -> None)
      in
      let rule headings (h : heading) =
        let about = ref None and says = ref None in
        let whens = ref [] and named = ref [] in
        let scope =
          ref (List.map (fun (s : Metamodel.slot) -> (s.var, s.kind)) h.given)
        in
        let later = ref false and always = ref false in
        List.iter
          (fun (c : Source.node) ->
            match Words.key c.text with
            | Some ("about", v) ->
                leaf c;
                once c.line "about" about v
            | Some ("when", _) ->
                if !later then
                  problem c.line
                    "`when:` comes before `named:` and `so that:`, so that \
                     they can use its names.";
                let ws, s = conditions matching !scope [ c ] in
                whens := !whens @ ws;
                scope := s
            | Some ("named", v) -> (
                later := true;
                if Metamodel.nameless to_ h.kind then
                  problem c.line
                    (sprintf
                       "%s is among the nameless kinds of %s, so what this \
                        rule makes is not named. Leave `named:` out."
                       h.kind to_.name);
                if !always then unreachable c.line "named";
                if c.children = [] then always := true;
                let whens, scope = conditions matching !scope c.children in
                let text, style = Style.cut (Phrase.normalise v) in
                match read_name from scope text with
                | Ok name ->
                    named := !named @ [ { line = c.line; name; style; whens } ]
                | Error e -> problem c.line (sprintf "In `named: %s`: %s" v e))
            | Some ("so that", "") ->
                later := true;
                once c.line "so that" says c.children
            | Some ("so that", _) ->
                later := true;
                problem c.line
                  "Each fact goes on its own line, indented under `so that:`."
            | _ ->
                problem c.line
                  (sprintf
                     "I don't understand %s in a rule. It can have `about:`, \
                      `when:`, `named:` and `so that:`."
                     (quoted c.text)))
          h.node.children;
        let statement (c : Source.node) =
          let whens, scope = conditions matching !scope c.children in
          let text = Phrase.normalise c.text in
          match read_statement from to_ headings ~makes:h.kind scope text with
          | Ok (form, terms) -> Some { line = c.line; text; form; terms; whens }
          | Error e ->
              problem c.line (sprintf "In %s: %s" (quoted text) e);
              None
        in
        {
          line = h.node.line;
          heading = h.written;
          phrase = h.parts;
          slots = h.given;
          makes = h.kind;
          about = Option.value !about ~default:"";
          whens = !whens;
          named = !named;
          says = List.filter_map statement (Option.value !says ~default:[]);
        }
      in
      let read_rules () =
        let before = List.length !problems in
        let headings = List.filter_map heading !rules in
        (* Two that differ only in the kinds of their slots would give two
           things one label, wherever two things of the input share one. *)
        let shape h =
          List.map
            (function
              | Phrase.Text t -> Phrase.Text (Words.lower t)
              | Phrase.Slot _ -> Phrase.Slot "")
            h.parts
        in
        List.iteri
          (fun i h ->
            match
              List.find_opt
                (fun o -> shape o = shape h)
                (List.filteri (fun j _ -> j < i) headings)
            with
            | Some o ->
                problem h.node.line
                  (sprintf
                     "%s reads the same as the rule on line %d. Reword one."
                     (quoted h.written) o.node.line)
            | None -> ())
          headings;
        if List.length !problems > before then (
          problem (List.hd !rules).line
            "What the rules say was not read, because of problems in their \
             first lines.";
          [])
        else List.map (rule headings) headings
      in
      let requires = if settled then read_requires () else [] in
      let rules = if settled then read_rules () else [] in
      Ok
        {
          transformation =
            {
              name = Option.value !name ~default:"";
              about = Option.value !about ~default:"";
              from;
              to_;
              matching;
              choices;
              defines = definitions;
              requires;
              rules;
            };
          problems = !problems;
          suggestions = !suggestions;
        }
