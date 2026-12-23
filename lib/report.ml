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
    if problems <> [] then [] else Model.failures c.metamodel c.rules m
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
  Printf.bprintf b "%s (a transformation from %s to %s): %s, %s, %s\n" t.name
    t.from.name t.to_.name
    (count (List.length t.choices) "choice" "choices")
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
      with_file read_file path (fun text ->
          match Transformation.metamodels_named text with
          | Error e -> unread path e
          | Ok (from, to_) ->
              let metamodel = with_metamodel ~read_file ~exists path in
              metamodel from (fun f ->
                  metamodel to_ (fun t ->
                      match
                        Transformation.read ~from:f.metamodel ~to_:t.metamodel
                          text
                      with
                      | Error e -> unread path e
                      | Ok c -> transformation c)))
  | _ ->
      ( 2,
        sprintf
          "%s is not a metamodel (NAME.domain), a model (NAME.model) or a \
           transformation (NAME.transform).\n"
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
                section b "Does not hold" broken;
                (1, Buffer.contents b)))
