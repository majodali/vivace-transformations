(** Writing a model as text, by a grammar. The text must say the whole model:
    what it would leave out is a reason to refuse. *)

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** Every way the facts of a line hold, with the names that it gives. *)
let solve (s : Condition.store) env (l : Grammar.line) : Condition.env list =
  let fit env args row =
    List.fold_left2
      (fun env arg v ->
        Option.bind env (fun env ->
            match arg with
            | Condition.Lit w -> if w = v then Some env else None
            | Ref x -> (
                match List.assoc_opt x env with
                | Some w -> if w = v then Some env else None
                | None -> Some (env @ [ (x, v) ]))
            | _ -> None))
      (Some env) args row
  in
  List.fold_left
    (fun envs (w : Condition.t) ->
      match w.body with
      | Fact (i, args) ->
          List.concat_map
            (fun env ->
              List.filter_map (fit env args) (Condition.candidates s env i args))
            envs
      | _ -> [])
    [ env ] l.whens
  |> List.sort_uniq compare

let indent s =
  String.split_on_char '\n' s
  |> List.map (fun l -> if l = "" then l else "  " ^ l)
  |> String.concat "\n"

(** The text of a valid model, with its things in the order in which they are
    written; or why there is none. *)
let model (g : Grammar.t) (m : Model.t) :
    (string * (string * string) list, string list) result =
  let s = Model.store m in
  let problems = ref [] in
  let problem p =
    if not (List.mem p !problems) then problems := !problems @ [ p ]
  in
  let said = Hashtbl.create 64 and written = Hashtbl.create 64 in
  let order = ref [] in
  let things = Hashtbl.create 64 and names = Hashtbl.create 64 in
  List.iter
    (fun (t : Model.thing) ->
      Hashtbl.replace things (t.kind, t.label) t;
      Hashtbl.add names (t.kind, t.name) t)
    m.things;
  let who = function
    | Some (v, k), env -> sprintf "the %s %s" k (quoted (List.assoc v env))
    | None, _ -> "the model"
  in
  let rec part (p : Grammar.part) env =
    String.concat "" (List.map (piece p env) p.body)
  and write scope env (l : Grammar.line) =
    List.iter
      (fun (w : Condition.t) ->
        match w.body with
        | Fact (i, args) ->
            Hashtbl.replace said
              ( i,
                List.map
                  (function
                    | Condition.Ref v -> List.assoc v env | Lit w -> w | _ -> "")
                  args )
              ()
        | _ -> ())
      l.whens;
    let item = function
      | Grammar.Fixed s -> s
      | Value v -> List.assoc v env
      | Quoted v ->
          let w = List.assoc v env in
          Quote.write (String.sub w 1 (String.length w - 2))
      | Name_of v ->
          let kind = List.assoc v scope in
          let t = Hashtbl.find things (kind, List.assoc v env) in
          if not (Grammar.fits g t.name) then
            problem
              (sprintf
                 "The %s %s has a name that %s cannot write. A name is %s." kind
                 (quoted t.name) g.name g.word_written);
          (* A name first given on the line speaks of a thing written
             elsewhere, and is all there is to find it by. *)
          if
            List.mem_assoc v l.binds
            && List.length (Hashtbl.find_all names (kind, t.name)) > 1
          then
            problem
              (sprintf
                 "Two %ss are named %s, and the text speaks of one of them by \
                  that name alone."
                 kind (quoted t.name));
          t.name
      | Part (i, v) ->
          let p = List.nth g.parts i in
          let own = fst (Option.get p.slot) in
          part p [ (own, List.assoc v env) ]
    in
    String.concat "" (List.map item l.items)
  and piece p env = function
    | Each { var; kind; layout; line } -> (
        let scope = Option.to_list p.slot @ [ (var, kind) ] in
        (* What the facts give, by thing; then the things as they are listed. *)
        let found = Hashtbl.create 16 in
        if line.whens <> [] then
          List.iter
            (fun e -> Hashtbl.replace found (List.assoc_opt var e) e)
            (List.rev (solve s env line));
        let texts =
          List.filter_map
            (fun label ->
              let env' =
                match Hashtbl.find_opt found (Some label) with
                | Some e -> Some e
                | None when line.whens = [] || Hashtbl.mem found None ->
                    Some (env @ [ (var, label) ])
                | None -> None
              in
              match env' with
              | None -> None
              | Some env ->
                  let key = (kind, label) in
                  if Hashtbl.mem written key then (
                    problem
                      (sprintf
                         "The %s %s would be written twice, and be two things \
                          when parsed."
                         kind (quoted label));
                    None)
                  else (
                    Hashtbl.replace written key ();
                    order := key :: !order;
                    Some (write scope env line)))
            (s.things kind)
        in
        match layout with
        | Joined -> String.concat "" texts
        | Between b -> String.concat b texts
        | Own_line _ when texts = [] -> ""
        | Own_line b ->
            "\n" ^ String.concat (b ^ "\n") (List.map indent texts) ^ "\n")
    | Write l -> one p env [ l ] ~must:true
    | Maybe l -> one p env [ l ] ~must:false
    | Either ls -> one p env ls ~must:true
  (* The first of some lines whose facts hold. *)
  and one p env ls ~must =
    match
      List.find_map
        (fun (l : Grammar.line) ->
          match solve s env l with [] -> None | envs -> Some (l, envs))
        ls
    with
    | Some (l, env :: more) ->
        if more <> [] then
          problem
            (sprintf
               "There is room for one, and the facts give %d, where line %d of \
                %s writes %s."
               (List.length more + 1)
               l.at g.name
               (who (p.slot, env)));
        write (Option.to_list p.slot @ l.binds) env l
    | _ ->
        if must then
          problem
            (sprintf "%s has no way to write %s: nothing from line %d holds."
               (String.capitalize_ascii g.name)
               (who (p.slot, env))
               (List.hd ls).at);
        ""
  in
  let text = part (List.hd g.parts) [] ^ "\n" in
  (* What is left out matters once nothing else is wrong. *)
  if !problems = [] then (
    List.iter
      (fun (t : Model.thing) ->
        if not (Hashtbl.mem written (t.kind, t.label)) then
          problem
            (sprintf "The text would leave out the %s %s." t.kind
               (quoted t.label)))
      m.things;
    if !problems = [] then
      List.iter
        (fun ((i, args) as fact) ->
          if not (Hashtbl.mem said fact) then
            problem
              (sprintf "The text would not say that %s."
                 (Phrase.render (List.nth g.of_.forms i).yes args)))
        m.facts);
  if !problems = [] then Ok (text, List.rev !order) else Error !problems

(** Whether what was parsed from a text is the model it was printed from, taking
    the things in the order in which they were written. *)
let is_back (mm : Metamodel.t) (m : Model.t) order (back : Model.t) =
  List.length order = List.length back.things
  &&
  let label = Hashtbl.create 64 and name = Hashtbl.create 64 in
  List.iter
    (fun (t : Model.thing) -> Hashtbl.replace name (t.kind, t.label) t.name)
    m.things;
  List.for_all2
    (fun (kind, l) (t : Model.thing) ->
      Hashtbl.replace label (kind, l) t.label;
      kind = t.kind
      && (Metamodel.nameless mm kind || Hashtbl.find name (kind, l) = t.name))
    order back.things
  &&
  let moved (i, args) =
    ( i,
      List.map2
        (fun (s : Metamodel.slot) v ->
          Option.value (Hashtbl.find_opt label (s.kind, v)) ~default:v)
        (List.nth mm.forms i : Metamodel.form).slots args )
  in
  List.sort compare (List.map moved m.facts) = List.sort compare back.facts
