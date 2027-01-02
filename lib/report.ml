(** What `transform check` says of a document, and its exit code: 0 when it is
    sound, 1 when it has problems, 2 when it cannot be read. *)

let sprintf = Printf.sprintf
let count = Words.count

let section b heading lines =
  if lines <> [] then (
    Printf.bprintf b "\n%s (%d)\n" heading (List.length lines);
    List.iter (fun m -> Printf.bprintf b "  - %s\n" m) lines)

let at (line, m) = sprintf "%s [line %d]" m line
let sorted l = List.stable_sort (fun (a, _) (b, _) -> compare a b) l
let says = List.map (fun (f : Model.failure) -> f.says)

let unread path (line, m) =
  (2, sprintf "%s cannot be read.\n  %s\n" path (at (line, m)))

let metamodel (c : Document.checked) =
  let m = c.metamodel in
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a metamodel): %s, %s, %s\n" m.name
    (count (List.length m.kinds) "kind of thing" "kinds of thing")
    (count (List.length m.forms) "fact" "facts")
    (count (List.length c.rules) "constraint" "constraints");
  section b "Problems" (List.map at (sorted c.problems));
  section b "Suggestions" (List.map at c.suggestions);
  Buffer.add_string b
    (if c.problems = [] then "\nSound.\n"
     else
       sprintf "\nNot sound: %s to fix.\n"
         (count (List.length c.problems) "problem" "problems"));
  ((if c.problems = [] then 0 else 1), Buffer.contents b)

let model (c : Document.checked) ((m : Model.t), problems) =
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a model of %s): %s, %s\n" m.name m.of_
    (count (List.length m.things) "thing" "things")
    (count (List.length m.facts) "fact" "facts");
  section b "Problems" (List.map at (sorted problems));
  let broken =
    if problems <> [] then [] else says (Model.failures c.metamodel c.rules m)
  in
  section b "Does not hold" broken;
  Buffer.add_string b
    (if problems <> [] then
       "\nNot checked against the constraints, because of the problems above.\n"
     else if broken <> [] then sprintf "\nNot a valid model of %s.\n" m.of_
     else
       sprintf "\nValid: every limit and all %s of %s hold.\n"
         (count (List.length c.rules) "constraint" "constraints")
         m.of_);
  ((if problems = [] && broken = [] then 0 else 1), Buffer.contents b)

let transformation (c : Transformation.checked) =
  let t = c.transformation in
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a transformation from %s to %s): %s, %s%s, %s\n" t.name
    t.from.name t.to_.name
    (count (List.length t.choices) "choice" "choices")
    (match t.defines with
    | [] -> ""
    | ds -> count (List.length ds) "definition" "definitions" ^ ", ")
    (count (List.length t.requires) "requirement" "requirements")
    (count (List.length t.rules) "rule" "rules");
  section b "Problems" (List.map at (sorted c.problems));
  section b "Suggestions" (List.map at c.suggestions);
  Buffer.add_string b
    (if c.problems = [] then "\nSound.\n"
     else
       sprintf "\nNot sound: %s to fix.\n"
         (count (List.length c.problems) "problem" "problems"));
  ((if c.problems = [] then 0 else 1), Buffer.contents b)

let with_file read_file path f =
  match read_file path with
  | Error e -> (2, sprintf "%s cannot be read.\n  %s\n" path e)
  | Ok text -> f text

(** A metamodel by its name: the file beside [path], or one that the tool
    carries. It must be sound. *)
let with_metamodel ~read_file ~exists path name f =
  let beside = Filename.concat (Filename.dirname path) (name ^ ".domain") in
  let sound where text =
    match Document.read text with
    | Error e -> unread where e
    | Ok c when c.problems <> [] ->
        let _, report = metamodel c in
        ( 1,
          sprintf "%s is not checked, because its metamodel is not sound.\n\n%s"
            path report )
    | Ok c -> f c
  in
  if exists beside then with_file read_file beside (sound beside)
  else
    match List.assoc_opt name Shipped.all with
    | Some text -> sound name text
    | None ->
        ( 2,
          sprintf
            "%s names the metamodel %s, and there is none: no file %s, and the \
             tool carries only %s.\n"
            path (Words.quoted name) beside
            (Words.and_list (List.map fst Shipped.all)) )

(** A transformation, checked or not, with the metamodel of its input, or of
    each input with its word, and that of its output. *)
let with_transformation ~read_file ~exists path f =
  with_file read_file path (fun text ->
      match Transformation.metamodels_named text with
      | Error e -> unread path e
      | Ok (line, from, to_) -> (
          let metamodel = with_metamodel ~read_file ~exists path in
          let read (from : Metamodel.t) inputs =
            metamodel to_ (fun to_ ->
                match Transformation.read ~from ~to_:to_.metamodel text with
                | Error e -> unread path e
                | Ok c -> f c inputs to_)
          in
          match from with
          | One from -> metamodel from (fun d -> read d.metamodel (`One d))
          | Two ((w, a), (w', b)) ->
              metamodel a (fun a ->
                  metamodel b (fun b ->
                      match
                        Pair.metamodel (w, a.metamodel) (w', b.metamodel)
                      with
                      | Error e -> unread path (line, e)
                      | Ok from -> read from (`Two ((w, a), (w', b)))))))

let grammar (c : Grammar.checked) =
  let g = c.grammar in
  let b = Buffer.create 256 in
  Printf.bprintf b "%s (a grammar of %s): %s\n" g.name g.of_.name
    (count (List.length g.parts) "part" "parts");
  section b "Problems" (List.map at (sorted c.problems));
  Buffer.add_string b
    (if c.problems = [] then "\nSound.\n"
     else
       sprintf "\nNot sound: %s to fix.\n"
         (count (List.length c.problems) "problem" "problems"));
  ((if c.problems = [] then 0 else 1), Buffer.contents b)

(** A grammar, checked or not, with its metamodel. *)
let with_grammar_text ~read_file ~exists path text f =
  match Grammar.grammar_of text with
  | Error e -> unread path e
  | Ok name ->
      with_metamodel ~read_file ~exists path name (fun d ->
          match Grammar.read ~of_:d.metamodel text with
          | Error e -> unread path e
          | Ok c -> f c d)

let with_grammar ~read_file ~exists path f =
  with_file read_file path (fun text ->
      with_grammar_text ~read_file ~exists path text f)

let check ~read_file ~exists path =
  match Filename.extension path with
  | ".domain" ->
      with_file read_file path (fun text ->
          match Document.read text with
          | Error e -> unread path e
          | Ok c -> metamodel c)
  | ".model" ->
      with_file read_file path (fun text ->
          match Model.metamodel_named text with
          | Error e -> unread path e
          | Ok name ->
              with_metamodel ~read_file ~exists path name (fun c ->
                  match Model.read c.metamodel text with
                  | Error e -> unread path e
                  | Ok r -> model c r))
  | ".transform" ->
      with_transformation ~read_file ~exists path (fun c _ _ ->
          transformation c)
  | ".grammar" -> with_grammar ~read_file ~exists path (fun c _ -> grammar c)
  | ".apply" ->
      (2, sprintf "%s is an application. Run `transform apply %s`.\n" path path)
  | _ ->
      ( 2,
        sprintf
          "%s is not a metamodel (NAME.domain), a model (NAME.model), a \
           transformation (NAME.transform) or a grammar (NAME.grammar).\n"
          path )

(** A domain document as a model of `domain-model`, written out. *)
let describe ~read_file path =
  if Filename.extension path <> ".domain" then
    (2, sprintf "%s is not a metamodel (NAME.domain).\n" path)
  else
    with_file read_file path (fun text ->
        match
          ( Document.read text,
            Document.read (List.assoc "domain-model" Shipped.all) )
        with
        | Error e, _ -> unread path e
        | _, Error e -> unread "domain-model" e
        | Ok c, _ when c.problems <> [] -> metamodel c
        | Ok c, Ok dm -> (
            let m = Describe.model ~domain_model:dm.metamodel c in
            match Model.failures dm.metamodel dm.rules m with
            | [] ->
                let left = Describe.left_out c in
                ( 0,
                  (if left = [] then ""
                   else
                     sprintf "# Not in this model of %s: %s.\n\n" path
                       (Words.and_list left))
                  ^ Model.print dm.metamodel m )
            | broken ->
                let b = Buffer.create 256 in
                Printf.bprintf b "%s does not give a valid model of %s.\n" path
                  dm.metamodel.name;
                section b "Does not hold" (says broken);
                (1, Buffer.contents b)))

(** The input of an application: NAME.domain, described, when the transformation
    is from `domain-model`; or NAME.model. It must be valid. *)
let with_input ~read_file ~exists path name (from : Document.checked) f =
  let beside ext = Filename.concat (Filename.dirname path) (name ^ ext) in
  let domain = beside ".domain" and model_ = beside ".model" in
  let of_domains = from.metamodel.name = "domain-model" in
  let not_applied report =
    sprintf "%s is not applied, because its input is not valid.\n\n%s" path
      report
  in
  if of_domains && exists domain then
    with_file read_file domain (fun text ->
        match Document.read text with
        | Error e -> unread domain e
        | Ok c when c.problems <> [] -> (1, not_applied (snd (metamodel c)))
        | Ok c -> (
            let m = Describe.model ~domain_model:from.metamodel c in
            match Model.failures from.metamodel from.rules m with
            | [] -> f m
            | _ -> (1, not_applied (snd (model from (m, []))))))
  else if exists model_ then
    with_file read_file model_ (fun text ->
        match Model.metamodel_named text with
        | Error e -> unread model_ e
        | Ok of_ when not (Words.same of_ from.metamodel.name) ->
            ( 1,
              sprintf
                "%s is not applied: %s is a model of %s, and the \
                 transformation is from %s.\n"
                path model_ of_ from.metamodel.name )
        | Ok _ -> (
            match Model.read from.metamodel text with
            | Error e -> unread model_ e
            | Ok ((m, problems) as r) ->
                if
                  problems <> []
                  || Model.failures from.metamodel from.rules m <> []
                then (1, not_applied (snd (model from r)))
                else f m))
  else
    ( 2,
      sprintf "%s applies to %s, and there is no file %s.\n" path
        (Words.quoted name)
        (if of_domains then domain ^ " or " ^ model_ else model_) )

(** The input of an application, or its two as one. *)
let with_inputs ~read_file ~exists path (line, (given : Pair.input)) from f =
  let with_input = with_input ~read_file ~exists path in
  match (given, from) with
  | One name, `One d -> with_input name d f
  | Two (a, b), `Two (((w, d), (w', d')) as from) -> (
      let named w =
        List.find_map (fun (x, n) -> if x = w then Some n else None) [ a; b ]
      in
      match (named w, named w') with
      | Some x, Some y ->
          with_input x d (fun x ->
              with_input y d' (fun y ->
                  let (_, (d : Document.checked)), (_, (d' : Document.checked))
                      =
                    from
                  in
                  f (Pair.model (w, d.metamodel, x) (w', d'.metamodel, y))))
      | _ ->
          unread path
            ( line,
              sprintf "The inputs of the transformation are called %s and %s."
                (Words.quoted w) (Words.quoted w') ))
  | One _, `Two ((w, _), (w', _)) ->
      unread path
        ( line,
          sprintf
            "The transformation has two inputs. Give both under `to:`, as `%s: \
             NAME` and `%s: NAME`."
            w w' )
  | Two _, `One _ ->
      unread path
        (line, "The transformation has one input. Give it as `to: NAME`.")

let apply ~read_file ~exists path =
  if Filename.extension path <> ".apply" then
    (2, sprintf "%s is not an application (NAME.apply).\n" path)
  else
    with_file read_file path (fun text ->
        match Application.names text with
        | Error e -> unread path e
        | Ok (name, input) -> (
            let beside n =
              Filename.concat (Filename.dirname path) (n ^ ".transform")
            in
            let hyphened =
              String.map (fun c -> if c = ' ' then '-' else c) name
            in
            match List.find_opt exists [ beside name; beside hyphened ] with
            | None ->
                ( 2,
                  sprintf "%s applies %s, and there is no file %s.\n" path
                    (Words.quoted name) (beside hyphened) )
            | Some file ->
                with_transformation ~read_file ~exists file (fun c from to_ ->
                    if c.problems <> [] then
                      ( 1,
                        sprintf
                          "%s is not applied, because its transformation is \
                           not sound.\n\n\
                           %s"
                          path
                          (snd (transformation c)) )
                    else
                      let t = c.transformation in
                      with_inputs ~read_file ~exists path input from (fun m ->
                          match Application.apply t ~to_ m text with
                          | Error e -> unread path e
                          | Ok (Made (out, settled)) ->
                              (0, Application.print t out settled)
                          | Ok (Refused (sections, last)) ->
                              let b = Buffer.create 256 in
                              Printf.bprintf b "%s applied to %s\n" t.name
                                m.name;
                              List.iter (fun (h, l) -> section b h l) sections;
                              Printf.bprintf b "\n%s\n" last;
                              (1, Buffer.contents b)))))

(** Whether two models say the same, whatever they call their things. *)
let same ~read_file ~exists a b =
  let load path f =
    with_file read_file path (fun text ->
        match Model.metamodel_named text with
        | Error e -> unread path e
        | Ok name ->
            with_metamodel ~read_file ~exists path name (fun c ->
                match Model.read c.metamodel text with
                | Error e -> unread path e
                | Ok (_, _ :: _) ->
                    ( 2,
                      sprintf "%s has problems. Run `transform check %s`.\n"
                        path path )
                | Ok (m, []) -> f c m))
  in
  load a (fun c x ->
      load b (fun c' y ->
          if c.metamodel <> c'.metamodel then
            ( 1,
              sprintf "They are models of different metamodels: %s and %s.\n"
                x.of_ y.of_ )
          else
            match Same.compare_models c.metamodel x y with
            | Same.Same ->
                (0, "The same, but for what things are called here.\n")
            | No_pairing things ->
                ( 1,
                  sprintf
                    "Not the same. Each thing has its like in the other, but \
                     no way to pair these makes the facts agree: %s.\n"
                    (Words.and_list
                       (List.map
                          (fun (t : Model.thing) -> Words.quoted t.label)
                          things)) )
            | Facts_differ ->
                ( 1,
                  "Not the same: their facts differ, though not of any thing.\n"
                )
            | Unmatched (xs, ys) ->
                let b' = Buffer.create 256 in
                Buffer.add_string b' "Not the same.\n";
                let show path (m : Model.t) things =
                  let next = Model.following c.metamodel m in
                  section b'
                    (sprintf "In %s, with no equal in the other" path)
                    (List.map
                       (fun (t : Model.thing) ->
                         let facts =
                           List.filter_map
                             (fun (i, args) ->
                               let f = List.nth c.metamodel.forms i in
                               if
                                 List.exists2
                                   (fun (s : Metamodel.slot) v ->
                                     s.kind = t.kind && v = t.label)
                                   f.slots args
                               then Some (Phrase.render f.yes args)
                               else None)
                             m.facts
                           @ List.filter_map
                               (fun (k, x, y) ->
                                 if k = t.kind && (x = t.label || y = t.label)
                                 then
                                   Some (sprintf "%s is listed before %s" x y)
                                 else None)
                               next
                         in
                         sprintf "The %s %s%s%s" t.kind (Words.quoted t.label)
                           (if t.name = t.label then ""
                            else sprintf ", named %s" (Words.quoted t.name))
                           (if facts = [] then "."
                            else ": " ^ String.concat "; " facts ^ "."))
                       things)
                in
                show a x xs;
                show b y ys;
                (1, Buffer.contents b')))

(** A sound grammar by its name, with its metamodel: the file NAME.grammar
    beside [path], or one that the tool carries. [undone] says what is not done
    if it is not sound. *)
let named_grammar ~read_file ~exists path name ~undone f =
  let beside = Filename.concat (Filename.dirname path) (name ^ ".grammar") in
  let sound (c : Grammar.checked) d =
    if c.problems = [] then f c.grammar d
    else
      ( 1,
        sprintf "%s is not %s, because the grammar is not sound.\n\n%s" path
          undone
          (snd (grammar c)) )
  in
  if exists beside then with_grammar ~read_file ~exists beside sound
  else
    match List.assoc_opt name Shipped.grammars with
    | Some text -> with_grammar_text ~read_file ~exists path text sound
    | None ->
        ( 2,
          sprintf
            "There is no grammar %s: no file %s, and the tool carries only %s.\n"
            (Words.quoted name) beside
            (Words.and_list (List.map fst Shipped.grammars)) )

(** A model written as text, by a grammar. The text is parsed again, and must
    give the same model. *)
let print ~read_file ~exists path name =
  named_grammar ~read_file ~exists path name ~undone:"printed"
    (fun g (d : Document.checked) ->
      with_file read_file path (fun text ->
          match Model.metamodel_named text with
          | Error e -> unread path e
          | Ok of_ when not (Words.same of_ d.metamodel.name) ->
              ( 1,
                sprintf
                  "%s is not printed: it is a model of %s, and %s is a grammar \
                   of %s.\n"
                  path of_ g.name d.metamodel.name )
          | Ok _ -> (
              match Model.read d.metamodel text with
              | Error e -> unread path e
              | Ok ((m, problems) as r) -> (
                  if
                    problems <> [] || Model.failures d.metamodel d.rules m <> []
                  then
                    ( 1,
                      sprintf
                        "%s is not printed, because it is not valid.\n\n%s" path
                        (snd (model d r)) )
                  else
                    let refused problems =
                      let b = Buffer.create 256 in
                      Printf.bprintf b "%s as %s\n" m.name g.name;
                      section b "Cannot be printed" problems;
                      (1, Buffer.contents b)
                    in
                    match Print.model g m with
                    | Error problems -> refused problems
                    | Ok (text, order) -> (
                        match Parse.model g ~name:m.name text with
                        | Ok { model = back; problems = []; disagrees = [] }
                          when Print.is_back d.metamodel m order back ->
                            (0, text)
                        | back ->
                            let why =
                              match back with
                              | Error e
                              | Ok { problems = e :: _; _ }
                              | Ok { disagrees = e :: _; _ } ->
                                  " " ^ at e
                              | Ok _ -> " It would be parsed as another model."
                            in
                            refused
                              [
                                sprintf
                                  "The text does not say this model to one who \
                                   parses it with the same grammar.%s The text \
                                   is:\n\n\
                                   %s"
                                  why text;
                              ])))))

(** A text read as a model, by a grammar. *)
let parse ~read_file ~exists path name =
  named_grammar ~read_file ~exists path name ~undone:"parsed"
    (fun g (d : Document.checked) ->
      with_file read_file path (fun text ->
          let name = Filename.remove_extension (Filename.basename path) in
          match Parse.model g ~name text with
          | Error e -> unread path e
          | Ok { model = m; problems; disagrees } -> (
              let refused heading lines =
                let b = Buffer.create 256 in
                Printf.bprintf b "%s as %s\n" path g.name;
                section b heading lines;
                Printf.bprintf b "\nNot a valid model of %s.\n" m.of_;
                (1, Buffer.contents b)
              in
              if problems <> [] then refused "Problems" (List.map at problems)
              else
                match Model.failures d.metamodel d.rules m with
                | [] when disagrees <> [] ->
                    let b = Buffer.create 256 in
                    Printf.bprintf b "%s as %s\n" path g.name;
                    section b "Does not agree with itself"
                      (List.map at disagrees);
                    (1, Buffer.contents b)
                | [] -> (0, Model.print d.metamodel m)
                | broken -> refused "Does not hold" (says broken))))
