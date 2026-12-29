(** Applying a transformation to a model, with its choices settled. The document
    is NAME.apply. The result is a model of the output metamodel, or the reasons
    why there is none.

    Rules match the input and the choices only, so the order they are taken in
    has no effect, and the work ends. What a rule makes is labelled by the
    rule's first line with its slots filled: the label is the trace. *)

type settled = { row : int * string list; default : bool }
(** A choice made: a fact of [matching], and whether it was a default. *)

type result_ =
  | Made of Model.t * settled list
  | Refused of (string * string list) list * string
      (** headings with what is wrong under each, and a last word *)

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** The transformation and the input or inputs that a document names. *)
let names text : (string * (int * Pair.input), int * string) result =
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
      match (find "apply", Pair.read "to" nodes) with
      | _, Some (Error e) -> Error e
      | Some a, Some (Ok t) -> Ok (a, t)
      | None, _ ->
          Error (1, "An application names its transformation: `apply: NAME`.")
      | _, None -> Error (1, "An application names its input: `to: NAME`."))

(** {1 The choices} *)

(** The choices as stated, each a fact of [matching]. *)
let read_choices (t : Transformation.t) (input : Model.t) nodes :
    settled list * (int * string) list =
  let problems = ref [] and rows = ref [] in
  let problem line s = problems := !problems @ [ (line, s) ] in
  let first = List.length t.from.forms in
  let choices =
    {
      t.matching with
      name = "the choices of " ^ t.name;
      forms = List.map (fun (c : Transformation.choice) -> c.form) t.choices;
    }
  in
  let leaf (n : Source.node) =
    match n.children with
    | g :: _ -> problem g.line "Nothing belongs under this line."
    | [] -> ()
  in
  let add line text (i, args) =
    let row = (first + i, args) in
    if List.exists (fun r -> r.row = row) !rows then
      problem line (sprintf "%s is stated twice." (quoted text))
    else rows := !rows @ [ { row; default = false } ]
  in
  let choice (n : Source.node) =
    let text = Phrase.normalise n.text in
    let len = String.length text in
    if n.children = [] then
      match Model.read_fact choices input.things text with
      | Ok r -> add n.line text r
      | Error e -> problem n.line e
    else
      (* A thing, and beneath it what is chosen of it. *)
      let label =
        if text.[len - 1] = ':' then String.trim (String.sub text 0 (len - 1))
        else text
      in
      match
        List.filter
          (fun (x : Model.thing) -> Words.same x.label label)
          input.things
      with
      | [] ->
          problem n.line
            (sprintf "%s is not a thing in %s." (quoted label) input.name)
      | things ->
          List.iter
            (fun (c : Source.node) ->
              leaf c;
              let text = Phrase.normalise c.text in
              let readings =
                List.map
                  (fun (x : Model.thing) ->
                    Model.read_fact ~it:(x.kind, x.label) choices input.things
                      text)
                  things
              in
              match
                List.sort_uniq compare
                  (List.filter_map Result.to_option readings)
              with
              | [ r ] -> add c.line text r
              | _ :: _ :: _ ->
                  problem c.line
                    (sprintf
                       "%s could be said of things of two kinds, both called \
                        %s here."
                       (quoted text) (quoted label))
              | [] -> (
                  match List.hd readings with
                  | Error e -> problem c.line e
                  | Ok _ -> ()))
            n.children
  in
  List.iter
    (fun (n : Source.node) ->
      match Words.key n.text with
      | Some (("apply" | "to" | "about"), v) when v <> "" -> leaf n
      | Some ("to", "") when n.children <> [] -> ()
      | Some ("choices", "") -> List.iter choice n.children
      | Some ("choices", _) ->
          problem n.line "Each goes on its own line, indented under `choices:`."
      | _ ->
          problem n.line
            (sprintf
               "I don't understand %s at the top of an application. The top \
                can hold: `apply:`, `to:`, `about:`, `choices:`."
               (quoted n.text)))
    nodes;
  List.iter
    (fun key ->
      match
        List.filter
          (fun (n : Source.node) ->
            match Words.key n.text with Some (k, _) -> k = key | None -> false)
          nodes
      with
      | _ :: n :: _ ->
          problem n.line (sprintf "`%s:` is said twice. It is said once." key)
      | _ -> ())
    [ "apply"; "to"; "about" ];
  (!rows, !problems)

let without at l = List.filteri (fun j _ -> j <> at) l

(** Every way to fill some slots with things. *)
let fill (s : Condition.store) (slots : Metamodel.slot list) :
    Condition.env list =
  List.fold_left
    (fun envs (x : Metamodel.slot) ->
      List.concat_map
        (fun e -> List.map (fun t -> e @ [ (x.var, t) ]) (s.things x.kind))
        envs)
    [ [] ] slots

(** What the defaults settle, where nothing is stated. *)
let defaults (t : Transformation.t) (input : Model.t) stated : settled list =
  let s = Model.store input in
  let first = List.length t.from.forms in
  List.concat
    (List.mapi
       (fun i (c : Transformation.choice) ->
         let limited =
           List.find_opt
             (fun (_, at) ->
               Metamodel.is_value t.matching
                 (List.nth c.form.slots at : Metamodel.slot).kind)
             c.form.limits
         in
         match (c.defaults, limited) with
         | [], _ | _, None -> []
         | _, Some (_, at) ->
             List.filter_map
               (fun env ->
                 let others = List.map snd env in
                 let said =
                   List.exists
                     (fun { row = j, r; _ } ->
                       j = first + i && without at r = others)
                     stated
                 in
                 if said then None
                 else
                   List.find_opt
                     (fun (d : Transformation.default) ->
                       Condition.solve_all s env d.whens <> [])
                     c.defaults
                   |> Option.map (fun (d : Transformation.default) ->
                       let rec put j = function
                         | rest when j = at -> d.value :: rest
                         | x :: rest -> x :: put (j + 1) rest
                         | [] -> []
                       in
                       { row = (first + i, put 0 others); default = true }))
               (fill s (without at c.form.slots)))
       t.choices)

let sentence (t : Transformation.t) (i, args) =
  Phrase.render (List.nth t.matching.forms i : Metamodel.form).yes args

(** The input and the choices with the defined facts that hold. *)
let define (t : Transformation.t) (chosen : Model.t) =
  let first = List.length t.from.forms + List.length t.choices in
  List.fold_left
    (fun (i, facts) (d : Transformation.definition) ->
      let s = Model.store { chosen with facts } in
      let rows =
        fill s d.fact.slots
        |> List.filter (fun e -> Condition.solve_all s e d.follows <> [])
        |> List.map (fun e -> (first + i, List.map snd e))
      in
      (i + 1, facts @ rows))
    (0, chosen.facts) t.defines
  |> fun (_, facts) -> { chosen with facts }

(** {1 Running the rules} *)

type made = {
  rule : Transformation.rule;
  args : string list;
  envs : Condition.env list;  (** every way its conditions hold *)
  label : string;
}

let unquote s = String.sub s 1 (String.length s - 2)

(** The choices that a thing rests on, and those its rule asks about and finds
    open. *)
let rests_on (t : Transformation.t) settled (m : made) =
  let first = List.length t.from.forms in
  let conditions =
    m.rule.whens
    @ List.concat_map (fun (n : Transformation.naming) -> n.whens) m.rule.named
    @ List.concat_map
        (fun (s : Transformation.statement) -> s.whens)
        m.rule.says
  in
  let choices = List.length t.choices in
  let rec asks envs (c : Condition.t) =
    match c.body with
    | (Fact (i, args) | No_fact (i, args) | Only (i, _, args))
      when i >= first + choices ->
        (* A defined fact rests on what its own conditions ask about. *)
        let d = List.nth t.defines (i - first - choices) in
        let inside env =
          List.map2
            (fun (s : Metamodel.slot) a ->
              match a with
              | Condition.Ref v | Bind v ->
                  Option.map (fun x -> (s.var, x)) (List.assoc_opt v env)
              | _ -> None)
            d.fact.slots args
          |> List.filter_map Fun.id
        in
        List.concat_map (asks (List.map inside envs)) d.follows
    | (Fact (i, args) | No_fact (i, args) | Only (i, _, args)) when i >= first
      ->
        let form = List.nth t.matching.forms i in
        List.map
          (fun env ->
            ( i,
              List.map2
                (fun (s : Metamodel.slot) a ->
                  match a with
                  | (Condition.Ref v | Bind v)
                    when not (Metamodel.is_value t.matching s.kind) ->
                      List.assoc_opt v env
                  | _ -> None)
                form.slots args ))
          envs
    | _ -> []
  in
  let asked =
    List.concat_map (asks m.envs) conditions |> List.sort_uniq compare
  in
  let found, still_open =
    List.partition_map
      (fun (i, known) ->
        match
          List.filter
            (fun { row = j, r; _ } ->
              i = j
              && List.for_all2
                   (fun k v -> match k with Some k -> k = v | None -> true)
                   known r)
            settled
        with
        | [] ->
            let form = List.nth t.matching.forms i in
            Right
              (Phrase.render form.yes
                 (List.map2
                    (fun k (s : Metamodel.slot) ->
                      Option.value k ~default:("{" ^ s.kind ^ "}"))
                    known form.slots))
        | rows -> Left rows)
      asked
  in
  let found =
    List.sort_uniq compare (List.concat found)
    |> List.map (fun c ->
        sprintf "`%s`%s" (sentence t c.row)
          (if c.default then " (by default)" else ""))
  in
  let parts =
    (if found = [] then [] else [ "It rests on " ^ Words.and_list found ^ "." ])
    @
    if still_open = [] then []
    else
      [
        "Nothing is chosen for "
        ^ Words.and_list (List.map (fun s -> "`" ^ s ^ "`") still_open)
        ^ ".";
      ]
  in
  if parts = [] then None
  else Some (sprintf "%s: %s" (quoted m.label) (String.concat " " parts))

(** [all] is the input with the choices and the defined facts. *)
let run (t : Transformation.t) (to_ : Document.checked) (all : Model.t) settled
    : result_ =
  let s = Model.store all in
  let problems = ref [] in
  let problem about line m =
    let p = (about, sprintf "%s [line %d]" m line) in
    if not (List.mem p !problems) then problems := !problems @ [ p ]
  in
  let label (r : Transformation.rule) args = Phrase.render r.phrase args in
  let made =
    List.concat_map
      (fun (rule : Transformation.rule) ->
        List.filter_map
          (fun start ->
            match Condition.solve_all s start rule.whens with
            | [] -> None
            | envs ->
                let args = List.map snd start in
                Some { rule; args; envs; label = label rule args })
          (fill s rule.slots))
      t.rules
  in
  let distinct l =
    List.fold_left
      (fun acc x -> if List.mem x acc then acc else acc @ [ x ])
      [] l
  in
  let rec text (term : Transformation.term) env =
    match term with
    | Value w -> w
    | Held v -> List.assoc v env
    | Name_of (v, k) -> quoted (s.name_of k (List.assoc v env))
    | Joined ts ->
        quoted (String.concat "" (List.map (fun t -> unquote (text t env)) ts))
    | It | Made _ -> assert false
  in
  let name m =
    if m.rule.named = [] then m.label
    else
      let names =
        List.concat_map
          (fun env ->
            Option.value ~default:[]
              (List.find_map
                 (fun (n : Transformation.naming) ->
                   match Condition.solve_all s env n.whens with
                   | [] -> None
                   | envs ->
                       Some
                         (List.map
                            (fun env ->
                              let name = unquote (text n.name env) in
                              match n.style with
                              | None -> name
                              | Some style -> (
                                  match Style.apply style name with
                                  | "" ->
                                      problem [ m ] n.line
                                        (sprintf
                                           "The name %s has no letter or digit \
                                            to make a name of."
                                           (quoted name));
                                      name
                                  | name -> name))
                            envs))
                 m.rule.named))
          m.envs
        |> distinct
      in
      match names with
      | [ n ] -> n
      | [] ->
          problem [ m ] m.rule.line
            (sprintf "%s has no name: no `named:` line of its rule applies."
               (quoted m.label));
          m.label
      | ns ->
          problem [ m ] m.rule.line
            (sprintf "%s is given %d names: %s. Neither is preferred."
               (quoted m.label) (List.length ns)
               (Words.and_list (List.map quoted ns)));
          m.label
  in
  let things =
    List.map
      (fun m -> Model.{ kind = m.rule.makes; label = m.label; name = name m })
      made
  in
  List.iteri
    (fun i m ->
      List.iteri
        (fun j o ->
          if j < i && m.rule.makes = o.rule.makes && Words.same m.label o.label
          then
            problem [ m; o ] m.rule.line
              (sprintf
                 "Two things are both %s, so the output could not tell them \
                  apart. Reword the first line of a rule."
                 (quoted m.label)))
        made)
    made;
  let facts =
    List.concat_map
      (fun m ->
        List.concat_map
          (fun (st : Transformation.statement) ->
            List.concat_map
              (fun env ->
                List.filter_map
                  (fun env ->
                    let missing = ref false in
                    let args =
                      List.map
                        (fun (term : Transformation.term) ->
                          match term with
                          | It -> m.label
                          | Made (i, vs) ->
                              let rule = List.nth t.rules i in
                              let args =
                                List.map (fun v -> List.assoc v env) vs
                              in
                              if
                                not
                                  (List.exists
                                     (fun o -> o.rule == rule && o.args = args)
                                     made)
                              then (
                                missing := true;
                                (* What was not made has choices behind it too. *)
                                let unmade =
                                  {
                                    rule;
                                    args;
                                    label = label rule args;
                                    envs =
                                      [
                                        List.map2
                                          (fun (s : Metamodel.slot) a ->
                                            (s.var, a))
                                          rule.slots args;
                                      ];
                                  }
                                in
                                problem [ m; unmade ] st.line
                                  (sprintf
                                     "%s speaks of %s, which is not made: the \
                                      conditions of the rule on line %d do not \
                                      hold."
                                     (quoted m.label)
                                     (quoted (label rule args))
                                     rule.line));
                              label rule args
                          | term -> text term env)
                        st.terms
                    in
                    if !missing then None else Some (st.form, args))
                  (Condition.solve_all s env st.whens))
              m.envs)
          m.rule.says)
      made
    |> distinct
  in
  let refuse heading (about : made list) lines =
    Refused
      ( [
          (heading, lines);
          ( "The choices behind it",
            List.filter_map (rests_on t settled) (distinct about) );
        ],
        sprintf
          "Nothing is made. The input and the choices met every requirement of \
           %s, so it lacks one that would have caught this."
          t.name )
  in
  if !problems <> [] then
    refuse "Cannot be made"
      (List.concat_map fst !problems)
      (List.map snd !problems)
  else
    let out =
      Model.{ name = all.name; of_ = t.to_.name; about = ""; things; facts }
    in
    match Model.failures to_.metamodel to_.rules out with
    | [] -> Made (out, settled)
    | broken ->
        let words =
          List.concat_map (fun (f : Model.failure) -> f.of_what) broken
        in
        refuse
          (sprintf "What it makes is not a valid model of %s" t.to_.name)
          (List.filter (fun m -> List.mem m.label words) made)
          (List.map (fun (f : Model.failure) -> f.says) broken)

(** Apply a transformation to an input that is valid. *)
let apply (t : Transformation.t) ~(to_ : Document.checked) (input : Model.t)
    text : (result_, int * string) result =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes -> (
      let stated, problems = read_choices t input nodes in
      let refused heading lines =
        Ok (Refused ([ (heading, lines) ], "Not applied."))
      in
      if problems <> [] then
        refused "Problems"
          (List.map
             (fun (line, m) -> sprintf "%s [line %d]" m line)
             (List.stable_sort (fun (a, _) (b, _) -> compare a b) problems))
      else
        let settled = stated @ defaults t input stated in
        let all =
          { input with facts = input.facts @ List.map (fun c -> c.row) settled }
        in
        let says = List.map (fun (f : Model.failure) -> f.says) in
        (* The input holds already, so what fails here is a choice. *)
        match
          Model.limit_failures t.matching all
          @ Model.circle_failures t.matching all
        with
        | _ :: _ as broken -> refused "Choices to settle" (says broken)
        | [] -> (
            let all = define t all in
            (* The facts and the choices had no circles, so these are defined. *)
            match
              Model.circle_failures t.matching all
              @ Model.rule_failures t.requires all
            with
            | _ :: _ as broken -> refused "Requirements not met" (says broken)
            | [] -> Ok (run t to_ all settled)))

(** The output as a document. Comments say what it was made from. *)
let print (t : Transformation.t) (m : Model.t) settled =
  let b = Buffer.create 1024 in
  Printf.bprintf b "# Made by applying %s to %s.\n" t.name m.name;
  if settled <> [] then Printf.bprintf b "# The choices:\n";
  List.iter
    (fun c ->
      Printf.bprintf b "#   %s%s\n" (sentence t c.row)
        (if c.default then " (by default)" else ""))
    (List.stable_sort (fun a b -> compare (fst a.row) (fst b.row)) settled);
  Buffer.add_char b '\n';
  Buffer.add_string b (Model.print t.to_ m);
  Buffer.contents b
