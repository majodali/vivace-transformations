(** Reading a text as a model, by the grammar that prints it.

    The grammar's lines are tried in order: the first `or:` that fits is taken,
    and `each` and `maybe:` take what there is. The facts under a line are
    stated when it fits. A name first given on a line speaks of a thing written
    somewhere in the text, so it is looked up once all of it is read. *)

type value =
  | Thing of int
  | Named of { kind : string; name : string; at : int }
      (** the thing of that name, and where it is spoken of *)
  | Word of string
  | Sought of int * string
      (** what a line that is found by facts calls so: the number of its search,
          and its name there *)

module Ints = Map.Make (Int)

type thing = { kind : string; within : int option; name : string option }

type search = {
  line : Grammar.line;
  known : (string * value) list;
  named : (string * (string * string * int)) list;
      (** what is found by name: its kind, name, and where that stands *)
  start : int;
}
(** A line with [where:]. What it names is found once the facts that it is found
    by are settled. *)

type taken = {
  spot : int;
  about : (string * value) list;  (** the thing that the part is about *)
  took : took;
}
(** What was read at a place, to be held against all that the text says. *)

and took =
  | Listed of {
      var : string;
      kind : string;
      any_order : bool;
      line : Grammar.line;
      all : value list;
    }
  | Passed of Grammar.line  (** a line that was not there *)

type state = {
  taken : taken list;  (** the last first *)
  searches : search list;  (** the last first *)
  pos : int;
  next : int;
  things : thing Ints.t;
  facts : (int * value list) list;  (** the last first *)
}

let sprintf = Printf.sprintf
let quoted = Words.quoted

let line_of text pos =
  let n = ref 1 in
  String.iteri (fun i c -> if i < pos && c = '\n' then incr n) text;
  !n

(** What stands at a place, for a message. *)
let found (g : Grammar.t) text pos =
  let n = String.length text in
  let in_quotes =
    if g.in_quotes <> Never && pos < n && text.[pos] = '"' then
      Option.map
        (fun stop -> String.sub text (pos + 1) (stop - pos - 1))
        (String.index_from_opt text (pos + 1) '"')
    else None
  in
  if pos >= n then "the text ends"
  else if in_quotes <> None then
    let there = Option.get in_quotes in
    sprintf "there is %s in double quotes%s" (quoted there)
      (if g.in_quotes = Needed then
         if Grammar.fits g there && not (Grammar.reserved g there) then
           ", a name that needs none"
         else if Grammar.fits_quotes there then ""
         else ", which is no name here"
       else if Grammar.reserved g there then ", a word that no name can be"
       else if Grammar.fits g there then ""
       else ", which is no name here")
  else
    let rec stop i =
      if i < n && Grammar.in_name g text.[i] then stop (i + 1) else i
    in
    let there = String.sub text pos (max 1 (stop pos - pos)) in
    sprintf "there is %s%s" (quoted there)
      (if Grammar.reserved g there then ", a word that no name can be" else "")

(** Everything but the looking up of names. An error has its line. *)
let read (g : Grammar.t) text : (state, int * string) result =
  let n = String.length text in
  (* The furthest place where something did not fit, and what would have. *)
  let furthest = ref 0 and wanted = ref [] in
  (* What is there and cannot be taken, where nothing else fits. *)
  let broken = ref None in
  let want pos what =
    if pos > !furthest then (
      furthest := pos;
      wanted := []);
    if pos = !furthest && not (List.mem what !wanted) then
      wanted := !wanted @ [ what ]
  in
  let at pos s =
    pos + String.length s <= n
    && Grammar.as_read g (String.sub text pos (String.length s))
       = Grammar.as_read g s
  in
  let skip pos =
    List.find_map
      (function
        | Grammar.One ' ' when at pos " " || at pos "\t" -> Some (pos + 1)
        | One '\n' when at pos "\n" || at pos "\r" -> Some (pos + 1)
        | One c when pos < n && text.[pos] = c -> Some (pos + 1)
        | To_line_end s when at pos s ->
            Some (Option.value (String.index_from_opt text pos '\n') ~default:n)
        | _ -> None)
      g.skip
  in
  (* What [f] finds, here or after what can be skipped. *)
  let rec find what f pos =
    match f pos with
    | Some r -> Some r
    | None -> (
        match skip pos with
        | Some next -> find what f next
        | None ->
            want pos what;
            None)
  in
  (* A word ends where a name would: `type` is not found in `typed`. *)
  let whole s pos =
    let stop = pos + String.length s in
    if
      at pos s
      && not
           (stop < n
           && Grammar.in_name g s.[String.length s - 1]
           && Grammar.in_name g text.[stop])
    then Some stop
    else None
  in
  let token s = find (quoted s) (whole s) in
  (* Its spaces and line ends are layout: what is skipped may stand there. *)
  let fixed s pos =
    String.split_on_char ' '
      (String.map (fun c -> if c = '\n' then ' ' else c) s)
    |> List.filter (( <> ) "")
    |> List.fold_left (fun pos t -> Option.bind pos (token t)) (Some pos)
  in
  (* A text that a name goes on from, as in "first_" and then a name: the word
     does not end between them, and nothing is skipped there. *)
  let joined s pos =
    let words =
      String.split_on_char ' '
        (String.map (fun c -> if c = '\n' then ' ' else c) s)
      |> List.filter (( <> ) "")
    in
    match List.rev words with
    | [] -> Some pos
    | last :: before ->
        let pos = fixed (String.concat " " (List.rev before)) pos in
        let start pos =
          let stop = pos + String.length last in
          if at pos last && stop < n && Grammar.in_name g text.[stop] then
            Some stop
          else None
        in
        Option.bind pos
          (find (sprintf "%s and a name right after it" (quoted last)) start)
  in
  let first c =
    g.word.first (if g.any_case then Char.lowercase_ascii c else c)
  in
  let name what =
    find what (fun pos ->
        if pos < n && first text.[pos] then (
          let i = ref (pos + 1) in
          while !i < n && Grammar.in_name g text.[!i] do
            incr i
          done;
          let name = Grammar.as_read g (String.sub text pos (!i - pos)) in
          if Grammar.reserved g name then None else Some (name, pos, !i))
        else if g.in_quotes <> Never && pos < n && text.[pos] = '"' then
          (* Within quotes a capital is not a small letter. *)
          Option.bind
            (String.index_from_opt text (pos + 1) '"')
            (fun stop ->
              let name = String.sub text (pos + 1) (stop - pos - 1) in
              let plain =
                Grammar.fits g name && not (Grammar.reserved g name)
              in
              if
                if g.in_quotes = Needed then
                  (not plain) && Grammar.fits_quotes name
                else plain
              then Some (name, pos, stop + 1)
              else None)
        else None)
  in
  let value kind =
    match (Metamodel.words_of g.of_ kind, Value.scan kind) with
    | Some ws, _ ->
        let ws =
          List.sort (fun a b -> compare (String.length b) (String.length a)) ws
        in
        find
          (sprintf "%s (%s)" (Words.a kind) (String.concat ", " ws))
          (fun pos ->
            List.find_map
              (fun w -> Option.map (fun stop -> (w, stop)) (whole w pos))
              ws)
    | None, Some scan ->
        find (Words.a kind) (fun pos ->
            Option.map
              (fun stop ->
                let w = String.sub text pos (stop - pos) in
                ((if kind = "number" then Value.canon_number w else w), stop))
              (scan text pos))
    | None, None -> fun _ -> None
  in
  let name_of kind = name (sprintf "the name of %s" (Words.a kind)) in
  let quoted_text what read =
    find what (fun pos ->
        match read text pos with
        | None -> None
        | Some (Ok (s, stop))
          when not (String.exists (fun c -> c = '"' || c < ' ') s) ->
            Some ("\"" ^ s ^ "\"", stop)
        | Some r ->
            let why =
              match r with
              | Error why -> why
              | Ok _ ->
                  "This text has a double quote, a line end or another control \
                   character in it, and a text of a model cannot hold one yet."
            in
            broken := Some (pos, why);
            None)
  in
  let ( let* ) = Option.bind in
  let rec item (l : Grammar.line) (st, env) = function
    | Grammar.Fixed s ->
        let* pos = fixed s st.pos in
        Some ({ st with pos }, env)
    | Value v ->
        let* w, pos = value (List.assoc v l.binds) st.pos in
        given v (Word w) ({ st with pos }, env)
    | Quoted v ->
        let* w, pos = quoted_text "a text in double quotes" Quote.read st.pos in
        given v (Word w) ({ st with pos }, env)
    | Single v ->
        let* w, pos =
          quoted_text "a text in single quotes" Quote.read_single st.pos
        in
        given v (Word w) ({ st with pos }, env)
    | As_name v ->
        let* w, _, pos = name "a name" st.pos in
        given v (Word (quoted w)) ({ st with pos }, env)
    | Part (i, v) ->
        let p = List.nth g.parts i in
        (* Beside a name that facts find, it speaks of what they find. *)
        let x =
          match List.assoc_opt v env with
          | Some ((Thing _ | Sought _) as x) -> x
          | _ -> Sought (List.length st.searches, v)
        in
        let* st = part p [ (fst (Option.get p.slot), x) ] st in
        Some (st, env)
    | Name_of v -> (
        match List.assoc_opt v env with
        | Some (Thing i) -> (
            let t = Ints.find i st.things in
            let* name, at, pos = name_of t.kind st.pos in
            match t.name with
            | Some other when other <> name ->
                want at (quoted other);
                None
            | _ ->
                let things = Ints.add i { t with name = Some name } st.things in
                Some ({ st with pos; things }, env))
        | _ ->
            let kind = List.assoc v l.binds in
            let* name, at, pos = name_of kind st.pos in
            given v (Named { kind; name; at }) ({ st with pos }, env))
  (* A name given on this line. The second time it must be the same. *)
  and given v x (st, env) =
    match (List.assoc_opt v env, x) with
    | None, _ -> Some (st, env @ [ (v, x) ])
    | Some (Named a), Named b when a.name = b.name -> Some (st, env)
    | Some (Word a), Word b when a = b -> Some (st, env)
    | _ -> None
  and line env st (l : Grammar.line) =
    let start = st.pos in
    let* st, env =
      let rec go (st, env) = function
        | [] -> Some (st, env)
        | Grammar.Fixed s :: ((Name_of _ | As_name _) :: _ as rest)
          when Grammar.goes_on g s ->
            let* pos = joined s st.pos in
            go ({ st with pos }, env) rest
        | i :: rest ->
            let* s = item l (st, env) i in
            go s rest
      in
      go (st, env) l.items
    in
    let id = List.length st.searches in
    let st =
      if l.wheres = [] then st
      else
        let named, words =
          List.partition_map
            (function
              | v, Named { kind; name; at } -> Left (v, (kind, name, at))
              | x -> Right x)
            env
        in
        {
          st with
          searches = { line = l; known = words; named; start } :: st.searches;
        }
    in
    let value v =
      match List.assoc_opt v env with
      | Some ((Thing _ | Word _ | Sought _) as x) -> x
      | Some x when l.wheres = [] -> x
      | _ -> Sought (id, v)
    in
    let facts =
      List.filter_map
        (fun (w : Condition.t) ->
          match w.body with
          | Fact (i, args) ->
              Some
                ( i,
                  List.map
                    (function
                      | Condition.Ref v -> value v
                      | Lit w -> Word w
                      | _ -> assert false)
                    args )
          | _ -> None)
        l.whens
    in
    Some { st with facts = List.rev_append facts st.facts }
  and part (p : Grammar.part) env st =
    List.fold_left
      (fun st piece -> Option.bind st (fun st -> read_piece p env st piece))
      (Some st) p.body
  and passed env spot st l =
    { st with taken = { spot; about = env; took = Passed l } :: st.taken }
  (* One thing that an `each` writes. *)
  and once (p : Grammar.part) env ~var ~kind (l : Grammar.line) st =
    if l.wheres <> [] then
      (* What is named again is found by the search of its line. *)
      let* st = line env st { l with binds = (var, kind) :: l.binds } in
      Some (st, Sought (List.length st.searches - 1, var))
    else
      let within =
        match p.slot with
        | Some (v, _) -> (
            match List.assoc v env with Thing i -> Some i | _ -> None)
        | None -> None
      in
      let id = st.next in
      let things = Ints.add id { kind; within; name = None } st.things in
      let* st =
        line (env @ [ (var, Thing id) ]) { st with next = id + 1; things } l
      in
      Some (st, Thing id)
  and between (layout : Grammar.layout) st =
    match layout with
    | (Between b | Own_line b) when b <> "" ->
        let* pos = fixed b st.pos in
        Some { st with pos }
    | _ -> Some st
  and read_piece p env st = function
    | Write l -> line env st l
    | Maybe l -> (
        match line env st l with
        | Some st -> Some st
        | None -> Some (passed env st.pos st l))
    | Either ls ->
        let rec first before = function
          | [] -> None
          | l :: rest -> (
              match line env st l with
              | None -> first (l :: before) rest
              | Some st' -> Some (List.fold_left (passed env st.pos) st' before)
              )
        in
        first [] ls
    | Blank -> Some st
    | Mixed (layout, eaches) ->
        (* Whatever fits next, for as long as something does. *)
        let spot = st.pos in
        let alls = List.map (fun e -> (e, ref [])) eaches in
        let one st =
          List.find_map
            (fun (e, all) ->
              match e with
              | Grammar.Each { var; kind; line = l; _ } -> (
                  match once p env ~var ~kind l st with
                  | Some (st', x) when st'.pos > st.pos ->
                      all := x :: !all;
                      Some st'
                  | _ -> None)
              | _ -> None)
            alls
        in
        let rec more st =
          match Option.bind (between layout st) one with
          | Some st -> more st
          | None -> st
        in
        let st = match one st with Some st -> more st | None -> st in
        Some
          (List.fold_left
             (fun st (e, all) ->
               match e with
               | Grammar.Each { var; kind; any_order; line; _ } ->
                   let all = List.rev !all in
                   let took = Listed { var; kind; any_order; line; all } in
                   { st with taken = { spot; about = env; took } :: st.taken }
               | _ -> st)
             st alls)
    | Each
        {
          var;
          kind;
          any_order;
          by_place = Some (f, within);
          layout;
          line = again;
        } ->
        (* What is there already, one after the other, and all of it. *)
        let there = List.assoc within env in
        let all =
          List.filter_map
            (function
              | f', [ x; y ] when f' = f && y = there -> Some x | _ -> None)
            st.facts
          |> List.sort compare
        in
        let l = { again with wheres = [] } in
        let spot = st.pos in
        let* st, _ =
          List.fold_left
            (fun acc x ->
              let* st, first = acc in
              let* st = if first then Some st else between layout st in
              let* st = line (env @ [ (var, x) ]) st l in
              Some (st, false))
            (Some (st, true))
            all
        in
        let took = Listed { var; kind; any_order; line = again; all } in
        Some { st with taken = { spot; about = env; took } :: st.taken }
    | Each { var; kind; any_order; by_place = None; layout; line = l } ->
        let once = once p env ~var ~kind l in
        let rec more st all =
          match Option.bind (between layout st) once with
          | Some (st', x) when st'.pos > st.pos -> more st' (x :: all)
          | _ -> (st, List.rev all)
        in
        let spot = st.pos in
        let st, all =
          match once st with Some (st, x) -> more st [ x ] | None -> (st, [])
        in
        let took = Listed { var; kind; any_order; line = l; all } in
        Some { st with taken = { spot; about = env; took } :: st.taken }
  in
  let start =
    {
      pos = 0;
      next = 0;
      things = Ints.empty;
      facts = [];
      searches = [];
      taken = [];
    }
  in
  let ended st =
    find "the end" (fun pos -> if pos >= n then Some st else None) st.pos
  in
  match Option.bind (part (List.hd g.parts) [] start) ended with
  | Some st -> Ok st
  | None -> (
      match !broken with
      | Some (pos, why) when pos >= !furthest -> Error (line_of text pos, why)
      | _ ->
          Error
            ( line_of text !furthest,
              sprintf "Here %s, where the grammar has %s."
                (found g text !furthest)
                (match List.rev !wanted with
                | [] -> "nothing"
                | [ w ] -> w
                | w :: ws -> String.concat ", " (List.rev ws) ^ " or " ^ w) ))

(** What each thing is called in the model: its name, after that of the thing it
    is written within. One without a name is numbered instead: [value 1.2] is
    the second within [value 1]. *)
let labels (g : Grammar.t) st =
  let used = Hashtbl.create 64 and count = Hashtbl.create 64 in
  let labels = Hashtbl.create 64 in
  Ints.iter
    (fun i (t : thing) ->
      let label =
        if Metamodel.nameless g.of_ t.kind then (
          let k =
            1
            + Option.value
                (Hashtbl.find_opt count (t.within, t.kind))
                ~default:0
          in
          Hashtbl.replace count (t.within, t.kind) k;
          match t.within with
          | None -> sprintf "%s %d" t.kind k
          | Some j when (Ints.find j st.things).kind = t.kind ->
              sprintf "%s.%d" (Hashtbl.find labels j) k
          | Some j -> sprintf "%s / %s %d" (Hashtbl.find labels j) t.kind k)
        else
          let name = Option.value t.name ~default:t.kind in
          match t.within with
          | Some j -> Hashtbl.find labels j ^ " / " ^ name
          | None -> name
      in
      let rec free k =
        let l = if k = 1 then label else sprintf "%s (%d)" label k in
        if Hashtbl.mem used (t.kind, Words.lower l) then free (k + 1) else l
      in
      let label = free 1 in
      Hashtbl.replace used (t.kind, Words.lower label) ();
      Hashtbl.replace labels i label)
    st.things;
  labels

(** Where a text does not say what it says elsewhere: the grammar would have
    printed more there, or in another order. *)
let disagreements (g : Grammar.t) text st ~value (m : Model.t) =
  let store = Model.store m in
  let say_of { spot; about; took } =
    let env = List.map (fun (v, x) -> (v, value x)) about in
    let say s = Some (line_of text spot, s) in
    match took with
    | Passed l ->
        let fact e (w : Condition.t) = Condition.render e w.text in
        List.nth_opt
          (Condition.solve_facts store [ env ] (l.whens @ l.wheres))
          0
        |> Fun.flip Option.bind (fun e ->
            say
              (sprintf
                 "Something is left out here. Elsewhere the text says that %s."
                 (Words.and_list (List.map (fact e) (l.whens @ l.wheres)))))
    | Listed { var; kind; any_order; line; all } -> (
        let all = List.map value all in
        let due = Print.due store env ~var ~kind line in
        let named ls = Words.and_list (List.map quoted ls) in
        match List.filter (fun l -> not (List.mem l all)) due with
        | [ l ] ->
            say
              (sprintf
                 "The %s %s is left out here. Elsewhere the text says that it \
                  belongs."
                 kind (quoted l))
        | _ :: _ as ls ->
            say
              (sprintf
                 "The %s %s are left out here. Elsewhere the text says that \
                  they belong."
                 (Metamodel.plural g.of_ kind)
                 (named ls))
        | [] when List.compare_lengths all due > 0 ->
            say (sprintf "One %s is here more than once." kind)
        | [] when all <> due && not any_order ->
            say
              (sprintf
                 "The %s here are not in the order in which they are first \
                  written: %s."
                 (Metamodel.plural g.of_ kind)
                 (named due))
        | [] -> None)
  in
  List.filter_map say_of (List.rev st.taken)
  |> List.fold_left (fun ps p -> if List.mem p ps then ps else p :: ps) []
  |> List.rev

type read = {
  model : Model.t;
  problems : (int * string) list;
      (** a problem for each name that is not the name of one thing *)
  disagrees : (int * string) list;
      (** where the text does not say what it says elsewhere *)
}

(** The model that a text says. [Error] when the text does not fit the grammar.
*)
let model (g : Grammar.t) ~name text : (read, int * string) result =
  Result.map
    (fun st ->
      let labels = labels g st in
      let problems = ref [] in
      let follows = ref [] in
      let problem at s =
        let p = (line_of text at, s) in
        if not (List.mem p !problems) then problems := !problems @ [ p ]
      in
      let things =
        List.map
          (fun (i, (t : thing)) ->
            let label = Hashtbl.find labels i in
            Model.
              {
                kind = t.kind;
                label;
                name = Option.value t.name ~default:label;
              })
          (Ints.bindings st.things)
      in
      let named = Hashtbl.create 64 in
      List.iter
        (fun (t : Model.thing) -> Hashtbl.add named (t.kind, t.name) t.label)
        things;
      let no_name kind name at =
        problem at
          (sprintf "%s is not the name of %s in this text." (quoted name)
             (Words.a kind))
      in
      let by_name kind name at =
        match Hashtbl.find_all named (kind, name) with
        | [ l ] -> Some l
        | [] ->
            no_name kind name at;
            None
        | l ->
            problem at
              (sprintf "%s is the name of %d %s in this text." (quoted name)
                 (List.length l)
                 (Metamodel.plural g.of_ kind));
            None
      in
      (* What each search found: nothing before it is made. *)
      let searches = Array.of_list (List.rev st.searches) in
      let found = Array.map (fun _ -> None) searches in
      let arg = function
        | Word w -> `Is w
        | Thing i -> `Is (Hashtbl.find labels i)
        | Named { kind; name; at } -> (
            match by_name kind name at with Some l -> `Is l | None -> `Lost)
        | Sought (i, v) -> (
            match found.(i) with
            | None -> `Later
            | Some env -> (
                match List.assoc_opt v env with
                | Some l -> `Is l
                | None -> `Lost))
      in
      let settle (i, args) =
        let args = List.map arg args in
        if List.mem `Lost args then `Lost
        else if List.mem `Later args then `Later i
        else `Is (i, List.map (function `Is w -> w | _ -> assert false) args)
      in
      let seen = Hashtbl.create 64 in
      let new_one fact =
        if Hashtbl.mem seen fact then false
        else (
          Hashtbl.replace seen fact ();
          true)
      in
      let model facts =
        Model.{ name; of_ = g.of_.name; about = ""; things; facts }
      in
      let search store (s : search) =
        let known =
          List.map
            (fun (v, x) ->
              (v, match arg x with `Is w -> w | _ -> assert false))
            s.known
        in
        (* Those that only their name finds, and those that facts find too. *)
        let alone, sought =
          List.partition
            (fun (v, _) -> not (List.exists (Grammar.mentions v) s.line.wheres))
            s.named
        in
        let alone =
          List.filter_map
            (fun (v, (kind, name, at)) ->
              Option.map (fun l -> (v, l)) (by_name kind name at))
            alone
        in
        let missing =
          List.filter
            (fun (_, (k, n, _)) -> not (Hashtbl.mem named (k, n)))
            sought
        in
        List.iter (fun (_, (k, n, at)) -> no_name k n at) missing;
        if missing <> [] then alone
        else
          (* A name that only one thing has is that thing. *)
          let start =
            List.filter_map
              (fun (v, (k, n, _)) ->
                match Hashtbl.find_all named (k, n) with
                | [ l ] -> Some (v, l)
                | _ -> None)
              sought
          in
          let accept v l =
            match List.assoc_opt v sought with
            | Some (k, n, _) -> List.mem l (Hashtbl.find_all named (k, n))
            | None -> true
          in
          let at =
            match List.rev sought with
            | (_, (_, _, at)) :: _ -> at
            | [] -> s.start
          in
          (* What is the same in every way that the facts have held so far. *)
          let common = function
            | [] -> []
            | e :: rest ->
                List.filter
                  (fun (v, x) ->
                    List.for_all (fun e -> List.assoc_opt v e = Some x) rest)
                  e
          in
          let rec go envs = function
            | [] -> envs
            | (w : Condition.t) :: rest -> (
                match Condition.solve_facts ~accept store envs [ w ] with
                | [] ->
                    let names =
                      List.map (fun (v, (_, n, _)) -> (v, n)) sought
                    in
                    let said =
                      sprintf "The text does not say that %s."
                        (Condition.render (names @ common envs) w.text)
                    in
                    (* What is not about a name here may only follow from
                       another name that is not found. *)
                    if List.exists (fun (v, _) -> Grammar.mentions v w) sought
                    then problem at said
                    else follows := (at, said) :: !follows;
                    []
                | envs -> go envs rest)
          in
          let envs = go [ known @ start ] s.line.wheres in
          let many v =
            let ls =
              List.sort_uniq compare (List.filter_map (List.assoc_opt v) envs)
            in
            let several = List.length ls > 1 in
            if several then
              problem at
                (match List.assoc_opt v sought with
                | Some (k, n, _) ->
                    sprintf "%s could be any of %d %s here: %s." (quoted n)
                      (List.length ls) (Metamodel.plural g.of_ k)
                      (Words.and_list (List.map quoted ls))
                | None ->
                    sprintf "{%s} could be any of %d here: %s." v
                      (List.length ls)
                      (Words.and_list (List.map quoted ls)));
            several
          in
          let vars =
            List.concat_map (List.map fst) envs
            |> List.sort_uniq compare
            |> List.filter (fun v ->
                List.mem_assoc v sought || Grammar.matters s.line v)
          in
          let unclear = List.filter many vars in
          match envs with e :: _ when unclear = [] -> alone @ e | _ -> alone
      in
      (* A search waits for the facts that it goes by, which may wait for what
         another finds. A grammar has no circles in this. *)
      let rec go () =
        if Array.mem None found then (
          let settled = List.rev_map settle st.facts in
          let waits =
            List.filter_map (function `Later i -> Some i | _ -> None) settled
          in
          let store =
            Model.store
              (model
                 (List.filter_map
                    (function `Is f -> Some f | _ -> None)
                    settled))
          in
          let ready =
            List.filter
              (fun i ->
                found.(i) = None
                && not
                     (List.exists
                        (fun (w : Condition.t) ->
                          match w.body with
                          | Fact (f, _) -> List.mem f waits
                          | _ -> false)
                        searches.(i).line.wheres))
              (List.init (Array.length searches) Fun.id)
          in
          List.map (fun i -> (i, search store searches.(i))) ready
          |> List.iter (fun (i, env) -> found.(i) <- Some env);
          if ready <> [] then go ())
      in
      go ();
      if !problems = [] then
        List.iter (fun (at, s) -> problem at s) (List.rev !follows);
      let facts =
        List.rev_map settle st.facts
        |> List.filter_map (function
          | `Is f when new_one f -> Some f
          | _ -> None)
      in
      let by_line = List.stable_sort (fun (a, _) (b, _) -> compare a b) in
      let model = model facts in
      let value x = match arg x with `Is w -> w | _ -> assert false in
      {
        model;
        problems = by_line !problems;
        disagrees =
          (if !problems = [] then by_line (disagreements g text st ~value model)
           else []);
      })
    (read g text)
