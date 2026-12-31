(** Reading a metamodel from its document, NAME.domain: Vivace's fact notation,
    with constraints, `exactly one`, named slots, and `not so:` optional. *)

open Metamodel

type checked = {
  metamodel : Metamodel.t;
  rules : Rule.t list;
  problems : (int * string) list;
  suggestions : (int * string) list;
}

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** Words that begin a line at the top of a model. *)
let taken = [ "model"; "metamodel"; "about"; "facts" ]

(** One kind of value and its words, added to [values]. *)
let read_value ~problem values (c : Source.node) =
  match Words.key c.text with
  | Some (k, ws) when k <> "" && Words.commas ws <> [] ->
      let ws = Words.commas ws in
      if List.mem k Value.built_in || List.mem_assoc k !values then
        problem c.line
          (sprintf "The kind of value %s is there already." (quoted k))
      else if
        List.length (List.sort_uniq compare (List.map Words.lower ws))
        < List.length ws
      then problem c.line (sprintf "%s has one word twice." (quoted k))
      else values := !values @ [ (k, ws) ]
  | _ ->
      problem c.line
        (sprintf
           "I can't read %s as a kind of value. Write its name and the words \
            it can be: `class: economy, business`."
           (quoted c.text))

(** A sentence with its slots: the phrase by kinds, and the slots. *)
let sentence base ~problem line s =
  let s = Phrase.normalise s in
  if not (Words.braces_ok s) then (
    problem line
      (sprintf
         "The braces in %s do not pair up. A slot is a kind in braces: \
          `{field} is in {record type}`."
         (quoted s));
    None)
  else
    let ok = ref true in
    let fail m =
      ok := false;
      problem line m
    in
    let phrase = Phrase.of_string s in
    let slots = ref [] in
    let parts =
      List.map
        (function
          | Phrase.Text t -> Phrase.Text t
          | Phrase.Slot inside ->
              let var, k = cut_slot inside in
              let kind =
                match kind_of base k with
                | Some k -> k
                | None -> (
                    match value_of base k with
                    | Some k -> k
                    | None ->
                        fail
                          (sprintf
                             "%s has a slot for %s, which is not a kind of \
                              thing (%s) nor a kind of value (%s)."
                             (quoted s) (quoted k)
                             (String.concat ", "
                                (List.map (fun k -> k.singular) base.kinds))
                             (String.concat ", "
                                (Value.built_in @ List.map fst base.values)));
                        k)
              in
              (match var with
              | Some v
                when v = "" || List.exists (fun x -> Words.same x.var v) !slots
                ->
                  fail
                    (sprintf "%s needs a name of its own for each slot."
                       (quoted s))
              | _ -> ());
              slots :=
                !slots @ [ { var = Option.value var ~default:kind; kind } ];
              Phrase.Slot kind)
        phrase
    in
    let rec touching = function
      | Phrase.Slot _ :: Phrase.Slot _ :: _ -> true
      | _ :: r -> touching r
      | [] -> false
    in
    if touching parts then
      fail
        (sprintf
           "%s has two slots with no word between them, so where one ends \
            cannot be told."
           (quoted s));
    if !ok then Some (parts, !slots) else None

(** A reader of fact forms, for one list of them: it keeps their shapes, so that
    two that read the same are refused. [also] names what else the caller reads
    under one. *)
let form_reader ?(what = "fact") ?(also = "") base ~problem ~suggest =
  let once line what r v =
    if !r <> None then
      problem line (sprintf "`%s:` is said twice. It is said once." what);
    r := Some v
  in
  let sentence = sentence base ~problem in
  let shapes = ref [] in
  let shape line (p : Phrase.t) written =
    let s = Words.lower (Phrase.to_string p) in
    (match List.assoc_opt s !shapes with
    | Some other ->
        problem line
          (sprintf "%s reads the same as the sentence on line %d. Reword one."
             (quoted written) other)
    | None -> ());
    shapes := (s, line) :: !shapes
  in
  let form (n : Source.node) =
    let about = ref None and no = ref None and called = ref None in
    let limits = ref [] and no_circles = ref false in
    let in_order = ref None in
    let body = sentence n.line n.text in
    List.iter
      (fun (c : Source.node) ->
        (match c.children with
        | g :: _ -> problem g.line "Nothing belongs under this line."
        | [] -> ());
        let limit l words =
          match body with
          | None -> ()
          | Some (_, slots) -> (
              let s = Words.after words c.text in
              let len = String.length s in
              let v =
                if len > 2 && s.[0] = '{' && s.[len - 1] = '}' then
                  String.trim (String.sub s 1 (len - 2))
                else ""
              in
              let at =
                List.mapi (fun i x -> (i, x)) slots
                |> List.filter (fun (_, x) -> Words.same x.var v)
              in
              match at with
              | [ (i, _) ] ->
                  if List.mem_assoc i (List.map (fun (l, i) -> (i, l)) !limits)
                  then
                    problem c.line
                      (sprintf "{%s} is limited twice. Say it once." v);
                  let others = List.filteri (fun j _ -> j <> i) slots in
                  if
                    l = Exactly
                    && (List.length others > 1
                       || List.exists (fun x -> is_value base x.kind) others)
                  then
                    problem c.line
                      (sprintf
                         "`exactly one {%s}` asks for one for each thing in \
                          the other slot, so the fact can have only one other \
                          slot, for a kind of thing. Say `at most one {%s}`, \
                          and under `must hold:` when there must be one."
                         v v)
                  else limits := !limits @ [ (l, i) ]
              | [] ->
                  problem c.line
                    (sprintf
                       "`%s` does not name a slot of %s. Its slots are: %s."
                       c.text (quoted n.text)
                       (if slots = [] then "none"
                        else
                          String.concat ", "
                            (List.map (fun x -> "{" ^ x.var ^ "}") slots)))
              | _ ->
                  problem c.line
                    (sprintf
                       "%s has {%s} more than once, so which is limited cannot \
                        be told. Name the slots: `{a: %s}`."
                       (quoted n.text) v v))
        in
        match Words.key c.text with
        | Some ("about", v) -> once c.line "about" about v
        | Some ("not so", v) -> once c.line "not so" no (c.line, v)
        | Some ("called", v) when v <> "" -> once c.line "called" called v
        | _ when Words.starts "at most one " c.text ->
            limit At_most "at most one "
        | _ when Words.starts "exactly one " c.text ->
            limit Exactly "exactly one "
        | _ when Words.same c.text "no circles" -> (
            if !no_circles then
              problem c.line "`no circles` is said twice. It is said once.";
            no_circles := true;
            match body with
            | Some (_, [ a; b ])
              when a.kind = b.kind && not (is_value base a.kind) ->
                ()
            | None -> ()
            | Some _ ->
                problem c.line
                  (sprintf
                     "`no circles` is for a %s that leads from a thing to \
                      another of its kind: two slots, both for one kind of \
                      thing. %s is not like that."
                     what (quoted n.text)))
        | _ when what = "fact" && Words.same c.text "in order" ->
            if !in_order <> None then
              problem c.line "`in order` is said twice. It is said once.";
            in_order := Some c.line
        | _ ->
            problem c.line
              (sprintf
                 "I don't understand %s under a %s. A %s can have `about:`, \
                  `not so:`, `at most one {SLOT}`, `exactly one {SLOT}`, `no \
                  circles`%s and `called:`."
                 (quoted c.text) what what
                 (if what = "fact" then ", `in order`" ^ also else also)))
      n.children;
    (match (!in_order, body) with
    | Some line, Some (_, slots) -> (
        match slots with
        | [ a; b ]
          when (not (is_value base a.kind))
               && (not (is_value base b.kind))
               && List.exists (fun (_, i) -> i = 1) !limits ->
            ()
        | _ ->
            problem line
              (sprintf
                 "`in order` is for a fact that puts things in one other: two \
                  slots, both for things, and `exactly one` or `at most one` \
                  of the second. %s is not like that."
                 (quoted n.text)))
    | _ -> ());
    match body with
    | None -> None
    | Some (yes, slots) ->
        shape n.line yes n.text;
        let no =
          Option.bind !no (fun (line, s) ->
              Option.bind (sentence line s) (fun (p, ss) ->
                  shape line p s;
                  if
                    List.map (fun x -> x.kind) ss
                    <> List.map (fun x -> x.kind) slots
                    || List.exists2 (fun a b -> a.var <> b.var) ss slots
                  then
                    problem line
                      (sprintf
                         "%s and its denial %s do not have the same slots in \
                          the same order."
                         (quoted n.text) (quoted s));
                  Some p))
        in
        if !about = None then
          suggest n.line (sprintf "%s has no `about:`." (quoted n.text));
        Some
          {
            line = n.line;
            written = Phrase.normalise n.text;
            yes;
            no;
            slots;
            about = Option.value !about ~default:"";
            limits = !limits;
            no_circles = !no_circles;
            in_order = !in_order <> None;
            called = !called;
          }
  in
  form

let read text : (checked, int * string) result =
  let problems = ref [] and suggestions = ref [] in
  let problem line s = problems := !problems @ [ (line, s) ] in
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes ->
      let name = ref None and about = ref None in
      let kinds = ref [] and values = ref [] in
      let facts = ref [] and musts = ref [] in
      let once line what r v =
        if !r <> None then
          problem line (sprintf "`%s:` is said twice. It is said once." what);
        r := Some v
      in
      let kind ~nameless line s =
        let s = Phrase.normalise s in
        let n = String.length s in
        let singular, plural =
          match String.index_opt s '(' with
          | Some i when s.[n - 1] = ')' ->
              ( String.trim (String.sub s 0 i),
                String.trim (String.sub s (i + 1) (n - i - 2)) )
          | _ -> (s, s ^ "s")
        in
        let bad w =
          w = "" || String.exists (fun c -> String.contains "(){}:\"" c) w
        in
        let used w =
          List.exists
            (fun k -> Words.same k.singular w || Words.same k.plural w)
            !kinds
        in
        if bad singular || bad plural then
          problem line
            (sprintf
               "I can't read %s as a kind. Write its name, and its plural in \
                brackets if it is not the name with an s: `person (people)`."
               (quoted s))
        else if used singular || used plural then
          problem line
            (sprintf "The kind %s, or its plural %s, is given twice."
               (quoted singular) (quoted plural))
        else (
          if List.exists (Words.same singular) Value.built_in then
            problem line
              (sprintf "%s is a kind of value already. Rename the kind."
                 (quoted singular));
          if List.exists (Words.same plural) taken then
            problem line
              (sprintf
                 "A model lists its things under the plural of their kind, and \
                  `%s:` begins another line of a model. Give the kind %s \
                  another plural."
                 plural (quoted singular));
          kinds := !kinds @ [ { singular; plural; nameless } ])
      in
      List.iter
        (fun (n : Source.node) ->
          let leaf () =
            match n.children with
            | g :: _ -> problem g.line "Nothing belongs under this line."
            | [] -> ()
          in
          match Words.key n.text with
          | Some ("domain", v) when v <> "" ->
              leaf ();
              once n.line "domain" name v
          | Some ("about", v) ->
              leaf ();
              once n.line "about" about v
          | Some ((("kinds" | "nameless kinds") as key), v) ->
              let kind = kind ~nameless:(key = "nameless kinds") in
              List.iter (kind n.line) (Words.commas v);
              List.iter
                (fun (c : Source.node) ->
                  List.iter (kind c.line) (Words.commas c.text))
                n.children
          | Some ("values", "") ->
              List.iter (read_value ~problem values) n.children
          | Some ("facts", "") -> facts := !facts @ n.children
          | Some ("must hold", "") -> musts := !musts @ n.children
          | Some ((("facts" | "must hold" | "values") as k), _) ->
              problem n.line
                (sprintf "Each goes on its own line, indented under `%s:`." k)
          | _ ->
              problem n.line
                (sprintf
                   "I don't understand %s at the top of a metamodel. The top \
                    can hold: `domain:`, `about:`, `kinds:`, `nameless \
                    kinds:`, `values:`, `facts:`, `must hold:`."
                   (quoted n.text)))
        nodes;
      if !name = None then
        problem 1 "A metamodel starts with its name: `domain: NAME`.";
      let base =
        {
          name = Option.value !name ~default:"";
          about = Option.value !about ~default:"";
          kinds = !kinds;
          values = !values;
          forms = [];
        }
      in
      List.iter
        (fun (k, _) ->
          if kind_of base k <> None then
            problem 1
              (sprintf "%s is both a kind of thing and a kind of value."
                 (quoted k)))
        base.values;
      let form =
        form_reader base ~problem ~suggest:(fun line s ->
            suggestions := !suggestions @ [ (line, s) ])
      in
      let forms = List.filter_map form !facts in
      let metamodel = { base with forms } in
      let rules =
        if !musts = [] then []
        else if !problems <> [] then (
          problem (List.hd !musts).line
            "The constraints were not read, because of the problems above.";
          [])
        else List.filter_map (Rule.read metamodel ~problem) !musts
      in
      List.iteri
        (fun i (n : Source.node) ->
          if
            List.exists
              (fun (o : Source.node) -> Words.same o.text n.text)
              (List.filteri (fun j _ -> j < i) !musts)
          then
            problem n.line
              (sprintf "Two constraints are called %s." (quoted n.text)))
        !musts;
      Ok { metamodel; rules; problems = !problems; suggestions = !suggestions }
