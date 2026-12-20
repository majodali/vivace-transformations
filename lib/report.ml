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
    if problems <> [] then []
    else Model.limit_failures c.metamodel m @ Model.rule_failures c.rules m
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

let check ~(read_file : string -> (string, string) result) path =
  let with_file path f =
    match read_file path with
    | Error e -> (2, sprintf "%s cannot be read.\n  %s\n" path e)
    | Ok text -> f text
  in
  match Filename.extension path with
  | ".domain" ->
      with_file path (fun text ->
          match Document.read text with
          | Error e -> unread path e
          | Ok c -> metamodel c)
  | ".model" ->
      with_file path (fun text ->
          match Model.metamodel_named text with
          | Error e -> unread path e
          | Ok name ->
              let mpath =
                Filename.concat (Filename.dirname path) (name ^ ".domain")
              in
              with_file mpath (fun mtext ->
                  match Document.read mtext with
                  | Error e -> unread mpath e
                  | Ok c when c.problems <> [] ->
                      let _, report = metamodel c in
                      ( 1,
                        sprintf
                          "%s is not checked, because its metamodel is not \
                           sound.\n\n\
                           %s"
                          path report )
                  | Ok c -> (
                      match Model.read c.metamodel text with
                      | Error e -> unread path e
                      | Ok r -> model c r)))
  | _ ->
      ( 2,
        sprintf
          "%s is neither a metamodel (NAME.domain) nor a model (NAME.model).\n"
          path )
