(** Writing a model as text, by a grammar. The text must say the whole model:
    what it would leave out is a reason to refuse. *)

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** Every way the facts of a line hold, with the names that it gives. *)
let solve (s : Condition.store) env (l : Grammar.line) : Condition.env list =
  let of_note e =
    List.filter (fun (v, _) -> List.mem_assoc v env || Grammar.matters l v) e
  in
  let envs = Condition.solve_facts s [ env ] (l.whens @ l.wheres) in
  if l.wheres = [] then envs
  else List.map of_note envs |> List.sort_uniq compare

(** The things that a list has, in the order of the model. *)
let due (s : Condition.store) env ~var ~kind (l : Grammar.line) =
  let all = s.things kind in
  if l.whens = [] && l.wheres = [] then all
  else
    let found = List.map (List.assoc_opt var) (solve s env l) in
    if List.mem None found then all
    else List.filter (fun x -> List.mem (Some x) found) all

(** A text being laid out. Breaks that meet make one, the longest; and none
    begins or ends the whole. *)
type laid = Text of string | Break of int | Further_in of laid list

let lay_out laid =
  let b = Buffer.create 1024 and due = ref 0 in
  let rec go depth = function
    | Text "" -> ()
    | Text s ->
        if !due > 0 then (
          if Buffer.length b > 0 then
            Buffer.add_string b (String.make !due '\n');
          Buffer.add_string b (String.make (2 * depth) ' '));
        due := 0;
        Buffer.add_string b s
    | Break n -> due := max !due n
    | Further_in l -> List.iter (go (depth + 1)) l
  in
  List.iter (go 0) laid;
  Buffer.contents b

let rec between sep = function
  | a :: (_ :: _ as rest) -> a @ sep @ between sep rest
  | [ a ] -> a
  | [] -> []

let own_line laid = [ Further_in (Break 1 :: laid); Break 1 ]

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
  let text v env =
    let w = List.assoc v env in
    String.sub w 1 (String.length w - 2)
  in
  let who = function
    | Some (v, k), env -> sprintf "the %s %s" k (quoted (List.assoc v env))
    | None, _ -> "the model"
  in
  let one_only p (l : Grammar.line) env n =
    if n > 1 then
      problem
        (sprintf
           "There is room for one, and the facts give %d, where line %d of %s \
            writes %s."
           n l.at g.name
           (who (p, env)))
  in
  let rec part (p : Grammar.part) env = List.concat_map (piece p env) p.body
  (* A name as it is written: in double quotes where it needs them. *)
  and spelled ~bare w =
    if
      g.in_quotes <> Needed || bare
      || (Grammar.fits g w && not (Grammar.reserved g w))
    then None
    else if Grammar.fits_quotes w then Some ("\"" ^ w ^ "\"")
    else None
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
    let item ~bare = function
      | Grammar.Fixed s -> [ Text s ]
      | Value v -> [ Text (List.assoc v env) ]
      | Quoted v -> [ Text (Quote.write (text v env)) ]
      | Single v -> [ Text (Quote.write_single (text v env)) ]
      | As_name v ->
          let w = text v env in
          let in_quotes = spelled ~bare w in
          if in_quotes <> None then ()
          else if not (Grammar.fits g w) then
            problem
              (sprintf
                 "The text %s is written as a name, and is not one. A name in \
                  %s is %s."
                 (quoted w) g.name (Grammar.names_written g))
          else if Grammar.reserved g w then
            problem
              (sprintf
                 "The text %s is written as a name, and is a word that %s \
                  keeps for itself."
                 (quoted w) g.name);
          [ Text (Option.value in_quotes ~default:w) ]
      | Name_of v ->
          let kind = List.assoc v scope in
          let t = Hashtbl.find things (kind, List.assoc v env) in
          let in_quotes = spelled ~bare t.name in
          if in_quotes <> None then ()
          else if not (Grammar.fits g t.name) then
            problem
              (sprintf
                 "The %s %s has a name that %s cannot write. A name is %s." kind
                 (quoted t.name) g.name (Grammar.names_written g))
          else if Grammar.reserved g t.name then
            problem
              (sprintf
                 "The %s %s has a name that %s keeps for itself. Give it \
                  another."
                 kind (quoted t.name) g.name);
          (* A name first given on the line speaks of a thing written
             elsewhere, and is all there is to find it by. *)
          if List.mem_assoc v l.binds && not (alone scope l env v kind t.name)
          then
            problem
              (sprintf
                 "Two %s are named %s, and the text speaks of one of them by \
                  that name alone."
                 (Metamodel.plural g.of_ kind)
                 (quoted t.name));
          [ Text (Option.value in_quotes ~default:t.name) ]
      | Part (i, v) ->
          let p = List.nth g.parts i in
          let own = fst (Option.get p.slot) in
          part p [ (own, List.assoc v env) ]
    in
    (* A name that goes on from a text is one word with it. *)
    let _, laid =
      List.fold_left_map
        (fun bare i ->
          ( (match i with Grammar.Fixed s -> Grammar.goes_on g s | _ -> false),
            item ~bare i ))
        false l.items
    in
    let laid = List.concat laid in
    if l.own then own_line laid else laid
  (* Whether a name finds one thing, by what the line is found by. *)
  and alone scope l env v kind name =
    let found v =
      List.mem_assoc v l.binds && List.mem (Grammar.Name_of v) l.items
    in
    let known =
      List.filter
        (fun (v, _) -> List.mem_assoc v (scope @ l.binds) && not (found v))
        env
    in
    let named v label =
      (not (found v))
      ||
      let k = List.assoc v l.binds in
      (Hashtbl.find things (k, label)).name
      = (Hashtbl.find things (k, List.assoc v env)).name
    in
    match Hashtbl.find_all names (kind, name) with
    | [] | [ _ ] -> true
    | _ ->
        List.exists (Grammar.mentions v) l.wheres
        && Condition.solve_facts ~accept:named s [ known ] l.wheres
           |> List.map (List.assoc_opt v)
           |> List.sort_uniq compare |> List.length < 2
  (* What an `each` writes, thing by thing. *)
  and texts (p : Grammar.part) env ~by_place ~var ~kind (line : Grammar.line) =
    let scope = Option.to_list p.slot @ [ (var, kind) ] in
    (* What the facts give, by thing; then the things as they are listed. *)
    let found = Hashtbl.create 16 in
    let free = line.whens = [] && line.wheres = [] in
    (* What is named again is found as any name on the line. *)
    let again = line.wheres <> [] in
    let said_by =
      if again && by_place = None then
        { line with binds = (var, kind) :: line.binds }
      else line
    in
    let all = if free then [] else solve s env line in
    List.iter
      (fun e -> Hashtbl.replace found (List.assoc_opt var e) e)
      (List.rev all);
    List.filter_map
      (fun label ->
        let env' =
          match Hashtbl.find_opt found (Some label) with
          | Some e -> Some e
          | None when free || Hashtbl.mem found None ->
              Some (env @ [ (var, label) ])
          | None -> None
        in
        Option.iter
          (fun e ->
            let given e =
              List.map (fun (v, _) -> List.assoc_opt v e) line.binds
            in
            List.filter (fun e -> List.assoc_opt var e = Some label) all
            |> List.map given |> List.sort_uniq compare |> List.length
            |> one_only (Some (var, kind)) line e)
          env';
        match env' with
        | None -> None
        | Some env ->
            let key = (kind, label) in
            if again then Some (write scope env said_by)
            else if Hashtbl.mem written key then (
              problem
                (sprintf
                   "The %s %s would be written twice, and be two things when \
                    parsed."
                   kind (quoted label));
              None)
            else (
              Hashtbl.replace written key ();
              order := key :: !order;
              Some (write scope env line)))
      (s.things kind)
  and arrange (layout : Grammar.layout) texts =
    match layout with
    | Joined -> List.concat texts
    | Between b -> between [ Text b ] texts
    | Lines n -> between [ Break n ] texts
    | Own_line _ when texts = [] -> []
    | Own_line b -> own_line (between [ Text b; Break 1 ] texts)
  and piece p env = function
    | Each { var; kind; by_place; layout; line; _ } ->
        arrange layout (texts p env ~by_place ~var ~kind line)
    | Mixed (layout, eaches) ->
        List.concat_map
          (function
            | Grammar.Each { var; kind; line; _ } ->
                texts p env ~by_place:None ~var ~kind line
            | _ -> [])
          eaches
        |> arrange layout
    | Blank -> [ Break 2 ]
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
        one_only p.slot l env (List.length more + 1);
        write (Option.to_list p.slot @ l.binds) env l
    | _ ->
        if must then
          problem
            (sprintf "%s has no way to write %s: nothing from line %d holds."
               (String.capitalize_ascii g.name)
               (who (p.slot, env))
               (List.hd ls).at);
        []
  in
  let text = lay_out (part (List.hd g.parts) []) ^ "\n" in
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
  && List.sort compare
       (List.map
          (fun (k, x, y) ->
            (k, Hashtbl.find label (k, x), Hashtbl.find label (k, y)))
          (Model.following mm m))
     = List.sort compare (Model.following mm back)
