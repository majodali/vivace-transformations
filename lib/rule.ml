(** A constraint of a metamodel: for each choice of some things, when certain
    conditions hold, others must. *)

type must =
  | Then of Condition.t list  (** all of them together *)
  | Either of Condition.t list * bool  (** one at least; or exactly one *)

type t = {
  name : string;
  line : int;
  about : string;
  each : (string * string) list;
  whens : Condition.t list;
  must : must;
}

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** Read one constraint. [problem] is told of every fault, with its line. *)
let read (m : Metamodel.t) ~(problem : int -> string -> unit) (n : Source.node)
    : t option =
  let faults = ref 0 in
  let problem line s =
    incr faults;
    problem line s
  in
  let about = ref None and each = ref [] and whens = ref [] in
  let thens = ref [] and eithers = ref [] and not_both = ref false in
  let scope = ref [] and must_scope = ref None in
  let begun () = !thens <> [] || !eithers <> [] in
  let condition place scope line v =
    if v = "" then (
      problem line "There is no condition on this line.";
      None)
    else
      match Condition.read m place scope line v with
      | Ok r -> Some r
      | Error e ->
          problem line e;
          None
  in
  let alternative line v =
    Option.iter
      (fun (c, _) -> eithers := !eithers @ [ c ])
      (condition Must !scope line v)
  in
  (* Whether a line of each sort was written, read or not. *)
  let said = ref [] in
  let has k = List.mem k !said in
  List.iter
    (fun (c : Source.node) ->
      (match c.children with
      | g :: _ -> problem g.line "Nothing belongs under this line."
      | [] -> ());
      let k = match Words.key c.text with Some (k, _) -> k | None -> "" in
      (match Words.key c.text with
      | Some ("about", v) ->
          if !about <> None then problem c.line "`about:` is said twice here.";
          about := Some v
      | Some ("for each", v) ->
          if has "when" || begun () || has "then" || has "either" then
            problem c.line
              "`for each:` comes first, so that the lines after it can use its \
               names.";
          let parts = Words.commas v in
          if parts = [] then problem c.line "`for each:` names nothing.";
          List.iter
            (fun p ->
              let len = String.length p in
              let inside =
                if
                  len > 2
                  && p.[0] = '{'
                  && String.index_opt p '}' = Some (len - 1)
                then Some (String.trim (String.sub p 1 (len - 2)))
                else None
              in
              match inside with
              | None ->
                  problem c.line
                    (sprintf
                       "I can't read %s. Name things by their kind: `for each: \
                        {a: field}, {b: field}`."
                       (quoted p))
              | Some inside -> (
                  let var, k = Metamodel.cut_slot inside in
                  let v = Option.value var ~default:k in
                  if Condition.find_var !scope v <> None then
                    problem c.line (Condition.clash v)
                  else
                    match Metamodel.kind_of m k with
                    | Some k ->
                        each := !each @ [ (v, k) ];
                        scope := !scope @ [ (v, k) ]
                    | None ->
                        problem c.line
                          (if Metamodel.is_value m k then
                             sprintf
                               "%s is a kind of value, and `for each:` goes \
                                through things. Name a value under `when:`, in \
                                a fact that has it."
                               (quoted k)
                           else
                             sprintf "%s is not a kind of thing here (%s)."
                               (quoted k)
                               (String.concat ", "
                                  (List.map
                                     (fun (k : Metamodel.kind) -> k.singular)
                                     m.kinds)))))
            parts
      | Some ("when", v) ->
          if has "then" || has "either" then
            problem c.line "`when:` comes before what must hold."
          else
            Option.iter
              (fun (w, s) ->
                whens := !whens @ [ w ];
                scope := s)
              (condition When !scope c.line v)
      | Some ("then", v) ->
          if has "either" then
            problem c.line
              "A constraint has `then:` or `either:`, not both. Write two \
               constraints."
          else
            Option.iter
              (fun (w, s) ->
                thens := !thens @ [ w ];
                must_scope := Some s)
              (condition Must
                 (Option.value !must_scope ~default:!scope)
                 c.line v)
      | Some ("either", v) ->
          if has "either" then
            problem c.line "`either:` is said once. The next ones are `or:`."
          else if has "then" then
            problem c.line
              "A constraint has `then:` or `either:`, not both. Write two \
               constraints."
          else alternative c.line v
      | Some ("or", v) ->
          if not (has "either") then problem c.line "`or:` follows `either:`."
          else alternative c.line v
      | _ when Words.same c.text "not both" || Words.same c.text "only one" ->
          let ors = List.length (List.filter (( = ) "or") !said) in
          if !not_both then
            problem c.line "That only one can hold is said twice. Say it once."
          else if Words.same c.text "not both" && ors <> 1 then
            problem c.line
              "`not both` speaks of two: one `either:` and one `or:` before \
               it. For more, write `only one`."
          else if Words.same c.text "only one" && ors < 2 then
            problem c.line
              "`only one` comes after an `either:` and two `or:` or more. For \
               two, write `not both`.";
          not_both := true
      | _ ->
          problem c.line
            (sprintf
               "I don't understand %s in a constraint. It can have `about:`, \
                `for each:`, `when:`, and then either `then:`, or `either:` \
                with `or:` and `not both` or `only one`."
               (quoted c.text)));
      said := k :: !said)
    n.children;
  if not (has "then" || has "either") then
    problem n.line
      (sprintf
         "The constraint %s says nothing that must hold. Add `then:` or \
          `either:`."
         (quoted n.text));
  if has "either" && not (has "or") then
    problem n.line
      (sprintf "The constraint %s has `either:` without `or:`." (quoted n.text));
  if !faults > 0 then None
  else
    Some
      {
        name = n.text;
        line = n.line;
        about = Option.value !about ~default:"";
        each = !each;
        whens = !whens;
        must =
          (if !eithers <> [] then Either (!eithers, !not_both) else Then !thens);
      }

(** {1 Checking} *)

type failure = { env : Condition.env; both_ways : bool; why : string list }

(** Every choice of things for which the constraint does not hold. Two failures
    that differ only in which name has which thing are one. *)
let failures (s : Condition.store) (r : t) : failure list =
  let line e (c : Condition.t) = Condition.render e c.text in
  let failed e =
    match r.must with
    | Then cs ->
        if Condition.solve_all s e cs <> [] then None
        else
          Some
            [
              "this must hold: " ^ String.concat "; and " (List.map (line e) cs);
            ]
    | Either (cs, exactly) -> (
        match List.filter (fun c -> Condition.solve s e c <> []) cs with
        | [] ->
            Some
              [
                "one of these must hold: "
                ^ String.concat "; or " (List.map (line e) cs);
              ]
        | _ :: _ :: _ as held when exactly ->
            Some
              [
                (if List.length cs = 2 then "these must not both hold: "
                 else "only one of these can hold: ")
                ^ String.concat "; and " (List.map (line e) held);
              ]
        | _ -> None)
  in
  let all =
    Condition.solve_each s r.each r.whens
    |> List.sort_uniq compare
    |> List.filter_map (fun e -> Option.map (fun w -> (e, w)) (failed e))
  in
  let each_kind v = List.assoc_opt v r.each in
  let key e =
    List.sort compare
      (List.map
         (fun (v, t) ->
           match each_kind v with
           | Some k -> ("kind " ^ k, t)
           | None -> ("name " ^ v, t))
         e)
  in
  List.fold_left
    (fun acc (env, why) ->
      if List.exists (fun f -> key f.env = key env) acc then
        List.map
          (fun f ->
            if key f.env = key env then { f with both_ways = true } else f)
          acc
      else acc @ [ { env; both_ways = false; why } ])
    [] all
