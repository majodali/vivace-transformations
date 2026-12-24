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

module Ints = Map.Make (Int)

type thing = { kind : string; within : int option; name : string option }

type state = {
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
  if pos >= n then "the text ends"
  else
    let rec stop i =
      if i < n && Grammar.in_name g text.[i] then stop (i + 1) else i
    in
    sprintf "there is %s"
      (quoted (String.sub text pos (max 1 (stop pos - pos))))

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
    pos + String.length s <= n && String.sub text pos (String.length s) = s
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
  let name kind =
    find
      (sprintf "the name of %s" (Words.a kind))
      (fun pos ->
        if pos < n && g.word.first text.[pos] then (
          let i = ref (pos + 1) in
          while !i < n && Grammar.in_name g text.[!i] do
            incr i
          done;
          Some (String.sub text pos (!i - pos), pos, !i))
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
  let quoted_text =
    find "a text in double quotes" (fun pos ->
        match Quote.read text pos with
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
        let* w, pos = quoted_text st.pos in
        given v (Word w) ({ st with pos }, env)
    | Part (i, v) ->
        let p = List.nth g.parts i in
        let* st = part p [ (fst (Option.get p.slot), List.assoc v env) ] st in
        Some (st, env)
    | Name_of v -> (
        match List.assoc_opt v env with
        | Some (Thing i) -> (
            let t = Ints.find i st.things in
            let* name, at, pos = name t.kind st.pos in
            match t.name with
            | Some other when other <> name ->
                want at (quoted other);
                None
            | _ ->
                let things = Ints.add i { t with name = Some name } st.things in
                Some ({ st with pos; things }, env))
        | _ ->
            let kind = List.assoc v l.binds in
            let* name, at, pos = name kind st.pos in
            given v (Named { kind; name; at }) ({ st with pos }, env))
  (* A name given on this line. The second time it must be the same. *)
  and given v x (st, env) =
    match (List.assoc_opt v env, x) with
    | None, _ -> Some (st, env @ [ (v, x) ])
    | Some (Named a), Named b when a.name = b.name -> Some (st, env)
    | Some (Word a), Word b when a = b -> Some (st, env)
    | _ -> None
  and line env st (l : Grammar.line) =
    let* st, env =
      List.fold_left
        (fun acc i -> Option.bind acc (fun s -> item l s i))
        (Some (st, env))
        l.items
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
                      | Condition.Ref v -> List.assoc v env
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
  and read_piece p env st = function
    | Write l -> line env st l
    | Maybe l -> Some (Option.value (line env st l) ~default:st)
    | Either ls -> List.find_map (line env st) ls
    | Each { var; kind; layout; line = l } ->
        let within =
          match p.slot with
          | Some (v, _) -> (
              match List.assoc v env with Thing i -> Some i | _ -> None)
          | None -> None
        in
        let one st =
          let id = st.next in
          let things = Ints.add id { kind; within; name = None } st.things in
          line (env @ [ (var, Thing id) ]) { st with next = id + 1; things } l
        in
        let between st =
          match layout with
          | (Between b | Own_line b) when b <> "" ->
              let* pos = fixed b st.pos in
              Some { st with pos }
          | _ -> Some st
        in
        let rec more st =
          match Option.bind (between st) one with
          | Some st' when st'.pos > st.pos -> more st'
          | _ -> st
        in
        Some (match one st with Some st -> more st | None -> st)
  in
  let start = { pos = 0; next = 0; things = Ints.empty; facts = [] } in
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

(** The model that a text says, with a problem for each name that is not the
    name of one thing. [Error] when the text does not fit the grammar. *)
let model (g : Grammar.t) ~name text :
    (Model.t * (int * string) list, int * string) result =
  Result.map
    (fun st ->
      let labels = labels g st in
      let problems = ref [] in
      let named = Hashtbl.create 64 in
      Ints.iter
        (fun i (t : thing) ->
          Option.iter (fun n -> Hashtbl.add named (t.kind, n) i) t.name)
        st.things;
      let arg = function
        | Word w -> Some w
        | Thing i -> Some (Hashtbl.find labels i)
        | Named { kind; name; at } -> (
            let problem s =
              let p = (line_of text at, s) in
              if not (List.mem p !problems) then problems := !problems @ [ p ];
              None
            in
            match Hashtbl.find_all named (kind, name) with
            | [ i ] -> Some (Hashtbl.find labels i)
            | [] ->
                problem
                  (sprintf "%s is not the name of %s in this text."
                     (quoted name) (Words.a kind))
            | l ->
                problem
                  (sprintf "%s is the name of %d %ss in this text."
                     (quoted name) (List.length l) kind))
      in
      let seen = Hashtbl.create 64 in
      let facts =
        List.filter_map
          (fun (i, args) ->
            let args = List.map arg args in
            if List.mem None args then None
            else
              let fact = (i, List.map Option.get args) in
              if Hashtbl.mem seen fact then None
              else (
                Hashtbl.replace seen fact ();
                Some fact))
          (List.rev st.facts)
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
      ( Model.{ name; of_ = g.of_.name; about = ""; things; facts },
        List.stable_sort (fun (a, _) (b, _) -> compare a b) !problems ))
    (read g text)
