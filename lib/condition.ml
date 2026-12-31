(** One line of a constraint: a fact of the metamodel, its denial, or a
    comparison, over named things. It is read against the metamodel, with every
    reading found and more than one refused; then worked out on a model in which
    what is not stated is not so. *)

open Metamodel

type arg =
  | Ref of string  (** a thing or value named before *)
  | Bind of string  (** the place that gives a name its thing or value *)
  | Any  (** [some {kind}], unnamed *)
  | Lit of string

type term = Var of string | Name_of of string * string | Const of string

type body =
  | Fact of int * arg list
  | No_fact of int * arg list  (** no such fact is stated *)
  | Only of int * int * arg list
      (** the fact is stated, and with the other places as filled it is stated
          of nothing else in this place *)
  | Compare of string * term * string * bool * term
      (** kind, left, the comparison's words, whether it is to hold, right *)
  | Before of int list * string * string * bool * string
      (** by one of these facts, which keep an order of a kind, the first thing
          is in the same thing as the second, and listed before it; and whether
          that is to hold *)

type t = { text : string; line : int; body : body }

type place =
  | When  (** a name given here stands for every match *)
  | Must  (** a name given here stands for some match *)

type scope = (string * string) list
(** Names and their kinds. *)

let quoted = Words.quoted

(** {1 Reading} *)

type raw = Braces of string * string | Literal of string

(** Every way a text fits a phrase, a slot taking braces (with [some], [no] or
    [only] before them) or a value written out. *)
let fits m (phrase : Phrase.t) text : raw list list =
  let len = String.length text in
  let lower = Words.lower text in
  let rec go parts at =
    match parts with
    | [] -> if at = len then [ [] ] else []
    | Phrase.Text p :: rest ->
        if Phrase.has_at ~lower ~at p then go rest (at + String.length p)
        else []
    | Phrase.Slot k :: rest ->
        let braces =
          List.concat_map
            (fun before ->
              let i = at + String.length before in
              if Phrase.has_at ~lower ~at before && i < len && text.[i] = '{'
              then
                match String.index_from_opt text i '}' with
                | None -> []
                | Some j ->
                    let inside = String.sub text (i + 1) (j - i - 1) in
                    List.map
                      (fun r -> Braces (String.trim before, inside) :: r)
                      (go rest (j + 1))
              else [])
            [ ""; "some "; "no "; "only " ]
        in
        let literal =
          match (words_of m k, Value.scan k) with
          | Some ws, _ ->
              List.concat_map
                (fun w ->
                  if Phrase.has_at ~lower ~at w then
                    List.map
                      (fun r -> Literal w :: r)
                      (go rest (at + String.length w))
                  else [])
                ws
          | None, Some scanner -> (
              match scanner text at with
              | Some stop ->
                  let w = String.sub text at (stop - at) in
                  let w = if k = "number" then Value.canon_number w else w in
                  List.map (fun r -> Literal w :: r) (go rest stop)
              | None -> [])
          | None, None -> []
        in
        braces @ literal
  in
  go phrase 0

let find_var (scope : scope) v =
  List.find_opt (fun (x, _) -> Words.same x v) scope

let sprintf = Printf.sprintf

let unknown_name m scope v =
  let names =
    if scope = [] then "Nothing has a name here yet."
    else
      sprintf "The names here are: %s."
        (String.concat ", " (List.map (fun (x, _) -> "{" ^ x ^ "}") scope))
  in
  if kind_of m v <> None || is_value m v then
    sprintf
      "{%s} is a kind, and nothing here has that name. For any one of them \
       write `some {%s}`; to name one, give it a name, as in `{x: %s}`. %s"
      v v v names
  else sprintf "Nothing here is called {%s}. %s" v names

let clash v = sprintf "The name {%s} is given twice. Each name is given once." v

(** What one slot of a sentence says, and the names known after it. *)
let slot m place ~denied ~outer (scope : scope) kind raw :
    (arg * bool * scope, string) result =
  let wrong what =
    Error (sprintf "%s stands where the fact has a %s." what kind)
  in
  let canon s =
    match kind_of m s with Some k -> Some k | None -> value_of m s
  in
  match raw with
  | Literal w -> Ok (Lit w, false, scope)
  | Braces (before, inside) -> (
      let var, k = cut_slot inside in
      match (before, var) with
      | "only", _ when denied || outer ->
          Error
            "A denial of `only` can be read two ways: of none, or of more than \
             one. Say which."
      | ("" | "only"), None -> (
          match find_var scope k with
          | Some (v, vk) ->
              if vk = kind then Ok (Ref v, false, scope)
              else wrong (sprintf "{%s}, a %s," v vk)
          | None -> Error (unknown_name m scope k))
      | "no", Some _ ->
          Error
            (sprintf
               "`no {%s}` gives a name to something that is not there. Write \
                `no {%s}`."
               inside k)
      | _, None -> (
          match canon k with
          | None -> Error (sprintf "%s is not a kind." (quoted k))
          | Some k' when k' <> kind -> wrong (sprintf "%s {%s}" before k)
          | Some _ when before = "no" ->
              if denied || outer then
                Error
                  (sprintf
                     "This denies twice: a denial, and `no {%s}`. Say it once."
                     k)
              else Ok (Any, true, scope)
          | Some _ ->
              if denied then
                Error
                  (sprintf
                     "A denial of `some {%s}` can be read two ways: of one of \
                      them, or of all. Write the fact itself with `no {%s}`."
                     k k)
              else Ok (Any, false, scope))
      | _, Some v -> (
          if denied || outer then
            Error
              (sprintf
                 "{%s} is given its name in a denial, where there is nothing \
                  to name. Name it on a line before."
                 v)
          else if find_var scope v <> None then Error (clash v)
          else
            match canon k with
            | None -> Error (sprintf "%s is not a kind." (quoted k))
            | Some k' when k' <> kind -> wrong (sprintf "{%s}" inside)
            | Some k' -> (
                let ok = Ok (Bind v, false, scope @ [ (v, k') ]) in
                match (place, before) with
                | When, ("" | "only") | Must, "some" -> ok
                | When, _ ->
                    Error
                      (sprintf
                         "Under `when:` a name stands for every match, so \
                          `some` does not fit. Write `{%s}`."
                         inside)
                | Must, "only" ->
                    Error
                      (sprintf
                         "`only {%s}` gives a name here. Give the name on a \
                          line before, and write `only {%s}`."
                         inside v)
                | Must, _ ->
                    Error
                      (sprintf
                         "{%s} gives a name to something that must exist. \
                          Write `some {%s}`."
                         inside inside))))

let sentence m place ~denied ~outer scope i (f : form) raws =
  let rec go scope kinds raws args none =
    match (kinds, raws) with
    | k :: kinds, r :: raws -> (
        match slot m place ~denied ~outer scope k r with
        | Error e -> Error e
        | Ok (a, n, scope) -> go scope kinds raws (a :: args) (none || n))
    | _ -> Ok (List.rev args, none, scope)
  in
  match go scope (List.map (fun s -> s.kind) f.slots) raws [] false with
  | Error e -> Error e
  | Ok (args, none, scope') -> (
      let has p =
        List.exists (function Braces (b, _) -> p b | _ -> false) raws
      in
      let binds = List.exists (function Bind _ -> true | _ -> false) args in
      let onlys =
        List.mapi (fun i r -> (i, r)) raws
        |> List.filter_map (function
          | i, Braces ("only", _) -> Some i
          | _ -> None)
      in
      if List.length onlys > 1 || (onlys <> [] && (none || has (( = ) "some")))
      then
        Error
          "`only` stands once in a sentence, without `some` or `no`. Say it in \
           two lines."
      else if none && has (( = ) "some") then
        Error
          "`some` and `no` in one sentence can be read two ways. Say it in two \
           lines."
      else if none && binds then
        Error
          "A sentence with `no` cannot also give a name. Name the thing on a \
           line before."
      else if none || denied || outer then Ok (No_fact (i, args), scope)
      else
        match onlys with
        | [ at ] -> Ok (Only (i, at, args), scope')
        | _ -> Ok (Fact (i, args), scope'))

(** {2 Comparisons} *)

type side = Typed of term * string | Word of string

(** An error is what to say. *)
let side m scope s : (side, string) result option =
  let n = String.length s in
  let braces s =
    let n = String.length s in
    if n > 2 && s.[0] = '{' && String.index_opt s '}' = Some (n - 1) then
      Some (String.trim (String.sub s 1 (n - 2)))
    else None
  in
  let var v k =
    match find_var scope v with
    | Some (v, vk) -> Some (k v vk)
    | None -> Some (Error (unknown_name m scope v))
  in
  let name_of = "the name of " in
  match braces s with
  | Some v -> var v (fun v k -> Ok (Typed (Var v, k)))
  | None -> (
      let rest = if Words.starts name_of s then Words.after name_of s else "" in
      match braces rest with
      | Some v ->
          var v (fun v k ->
              match no_name m v k with
              | Some why -> Error why
              | None -> Ok (Typed (Name_of (v, k), "text")))
      | None ->
          if n = 0 || String.contains s '{' then None
          else
            let whole k =
              match Value.scan k with
              | Some f when f s 0 = Some n ->
                  let s = if k = "number" then Value.canon_number s else s in
                  Some (Ok (Typed (Const s, k)))
              | _ -> None
            in
            Some
              (Option.value
                 (List.find_map whole Value.built_in)
                 ~default:(Ok (Word s))))

(** The comparisons of a kind: words, and whether they say it holds. *)
let comparisons k =
  List.concat_map
    (fun (c : Value.comparison) ->
      let rest = String.sub c.words 2 (String.length c.words - 2) in
      [ (c.words, c.words, true); ("is not" ^ rest, c.words, false) ])
    (Value.comparisons k)

let compare_readings m scope text =
  let spellings =
    List.sort_uniq compare
      (List.concat_map
         (fun k -> List.map (fun (w, _, _) -> w) (comparisons k))
         [ "date"; "number"; "text" ])
    @ [ "is listed before"; "is not listed before" ]
  in
  let n = String.length text and lower = Words.lower text in
  let at_each w =
    let w = " " ^ w ^ " " in
    let k = String.length w in
    List.init (max 0 (n - k + 1)) Fun.id
    |> List.filter_map (fun i ->
        if Phrase.has_at ~lower ~at:i w then
          Some (String.sub text 0 i, String.sub text (i + k) (n - i - k))
        else None)
  in
  List.concat_map
    (fun w ->
      List.filter_map
        (fun (l, r) ->
          match (side m scope l, side m scope r) with
          | None, _ | _, None -> None
          | Some (Error e), _ | _, Some (Error e) -> Some (Error e)
          | Some (Ok l), Some (Ok r) -> (
              let make k l r =
                let listed = String.ends_with ~suffix:"listed before" w in
                match
                  List.find_opt (fun (s, _, _) -> s = w) (comparisons k)
                with
                | Some (_, words, holds) ->
                    Some (Ok (Compare (k, l, words, holds, r)))
                | None when listed && not (is_value m k) -> (
                    match (orders m k, l, r) with
                    | (_ :: _ as forms), Var l, Var r ->
                        let holds = w = "is listed before" in
                        Some (Ok (Before (forms, k, l, holds, r)))
                    | _ ->
                        Some
                          (Error
                             (sprintf
                                "The %s have no order: no fact that puts them \
                                 in something is `in order`."
                                (plural m k))))
                | None ->
                    Some
                      (Error
                         (sprintf
                            "A %s is not compared with `%s`. It takes: %s." k w
                            (String.concat ", "
                               (List.map (fun (s, _, _) -> s) (comparisons k)))))
              in
              let word k w' put =
                match words_of m k with
                | None -> None
                | Some ws -> (
                    match List.find_opt (Words.same w') ws with
                    | Some w' -> put (Const w')
                    | None ->
                        Some
                          (Error
                             (sprintf "%s is not a %s. %s" (quoted w') k
                                (how_written m k))))
              in
              match (l, r) with
              | Typed (l, k), Typed (r, k') ->
                  if k = k' then make k l r
                  else
                    Some (Error (sprintf "This compares a %s with a %s." k k'))
              | Typed (l, k), Word w' -> word k w' (fun r -> make k l r)
              | Word w', Typed (r, k) -> word k w' (fun l -> make k l r)
              | Word _, Word _ -> None))
        (at_each w))
    spellings

let outer_denial = "it is not so that "

(** The sentences of a metamodel nearest to a text, by the words they share. *)
let closest m text =
  let dull = [ "is"; "are"; "a"; "an"; "the"; "not"; "no"; "some"; "of" ] in
  let ws =
    String.split_on_char ' ' (Words.lower text)
    |> List.filter (fun w -> w <> "" && w.[0] <> '{' && not (List.mem w dull))
  in
  List.filter_map
    (fun f ->
      let n =
        List.length (List.filter (fun w -> List.mem w ws) (Phrase.words f.yes))
      in
      if n = 0 then None else Some (n, f.written))
    m.forms
  |> List.stable_sort (fun (a, _) (b, _) -> compare b a)
  |> List.filteri (fun i _ -> i < 3)
  |> List.map (fun (_, w) -> "`" ^ w ^ "`")

let read m place (scope : scope) line text : (t * scope, string) result =
  let text = Phrase.normalise text in
  let facts ~outer text =
    List.concat
      (List.mapi
         (fun i f ->
           let of_ ~denied p =
             List.map
               (sentence m place ~denied ~outer scope i f)
               (fits m p text)
           in
           of_ ~denied:false f.yes
           @
           match f.no with
           | None -> []
           | Some no ->
               if outer && fits m no text <> [] then
                 [ Error "This denies twice. Say the fact itself." ]
               else of_ ~denied:true no)
         m.forms)
  in
  let outer = Words.starts outer_denial text in
  let readings =
    if outer then facts ~outer (Words.after outer_denial text)
    else
      facts ~outer text
      @ List.map
          (Result.map (fun b -> (b, scope)))
          (compare_readings m scope text)
  in
  let good =
    List.sort_uniq compare (List.filter_map Result.to_option readings)
  in
  match good with
  | [ (body, scope) ] -> Ok ({ text; line; body }, scope)
  | _ :: _ :: _ ->
      Error
        (sprintf
           "%s can be read in more than one way, and nothing is chosen between \
            them. Reword one of the facts it fits."
           (quoted text))
  | [] -> (
      match
        List.find_map (function Error e -> Some e | Ok _ -> None) readings
      with
      | Some e -> Error (sprintf "In %s: %s" (quoted text) e)
      | None ->
          let near = closest m text in
          Error
            (sprintf "%s is not a fact of %s or a comparison.%s" (quoted text)
               m.name
               (if near = [] then ""
                else " Closest: " ^ String.concat "; " near ^ ".")))

(** {1 Working out} *)

type store = {
  things : string -> string list;  (** the labels of a kind *)
  name_of : string -> string -> string;  (** kind, label *)
  place : string -> string -> int;
      (** kind, label: the place of a thing among those of its kind *)
  rows : int -> string list list;  (** the facts stated of a form *)
  rows_with : int -> int -> string -> string list list;
      (** those with a given thing or value in a given slot *)
}

type env = (string * string) list

let fit (env : env) args row : env option =
  let rec go env args row =
    match (args, row) with
    | [], [] -> Some env
    | Any :: args, _ :: row -> go env args row
    | Lit w :: args, v :: row -> if w = v then go env args row else None
    | Ref x :: args, v :: row ->
        if List.assoc x env = v then go env args row else None
    | Bind x :: args, v :: row -> go (env @ [ (x, v) ]) args row
    | _ -> None
  in
  go env args row

(** The facts of a form that could fit: looked up by the first slot whose
    filling is known, if there is one. *)
let candidates (s : store) (env : env) i args =
  let rec known at = function
    | [] -> s.rows i
    | Lit w :: _ -> s.rows_with i at w
    | Ref x :: rest -> (
        match List.assoc_opt x env with
        | Some w -> s.rows_with i at w
        | None -> known (at + 1) rest)
    | _ :: rest -> known (at + 1) rest
  in
  known 0 args

(** Every way a condition holds, each with the names it gives. *)
let solve (s : store) (env : env) (c : t) : env list =
  match c.body with
  | Fact (i, args) -> List.filter_map (fit env args) (candidates s env i args)
  | No_fact (i, args) ->
      if List.exists (fun r -> fit env args r <> None) (candidates s env i args)
      then []
      else [ env ]
  | Only (i, at, args) ->
      let rows = s.rows i in
      let others r = List.filteri (fun j _ -> j <> at) r in
      List.filter
        (fun r ->
          not (List.exists (fun r' -> r' <> r && others r' = others r) rows))
        rows
      |> List.filter_map (fit env args)
  | Compare (k, l, words, holds, r) ->
      let term = function
        | Var v -> List.assoc v env
        | Name_of (v, k) -> quoted (s.name_of k (List.assoc v env))
        | Const c -> c
      in
      let l = term l and r = term r in
      let order =
        if List.mem k Value.built_in then Value.order k l r else compare l r
      in
      let c =
        List.find
          (fun (c : Value.comparison) -> c.words = words)
          (Value.comparisons k)
      in
      if c.holds order = holds then [ env ] else []
  | Before (forms, k, a, holds, b) ->
      let a = List.assoc a env and b = List.assoc b env in
      let within i x = List.map (fun r -> List.nth r 1) (s.rows_with i 0 x) in
      let together i =
        List.exists (fun y -> List.mem y (within i b)) (within i a)
      in
      let before = s.place k a < s.place k b && List.exists together forms in
      if before = holds then [ env ] else []

let solve_all s env cs =
  List.fold_left
    (fun envs c -> List.concat_map (fun e -> solve s e c) envs)
    [ env ] cs

(** Every way the conditions hold, over every choice of things for [each]. A
    fact is looked up first and says which things to try, so that few are tried
    in vain. The names of [each] come first in what is found, in their order. *)
let solve_each s (each : scope) cs : env list =
  let choose envs v =
    let things = s.things (List.assoc v each) in
    List.concat_map (fun e -> List.map (fun t -> e @ [ (v, t) ]) things) envs
  in
  let unbound bound vs =
    List.filter (fun (v, _) -> List.mem v vs && not (List.mem v bound)) each
    |> List.map fst
  in
  let refs = List.filter_map (function Ref v -> Some v | _ -> None) in
  let step (envs, bound) c =
    match c.body with
    | Fact (i, args) ->
        (* The first mention of a thing not chosen yet is what chooses it. *)
        let fresh = ref (unbound bound (refs args)) in
        let chosen = !fresh in
        let args =
          List.map
            (function
              | Ref v when List.mem v !fresh ->
                  fresh := List.filter (( <> ) v) !fresh;
                  Bind v
              | a -> a)
            args
        in
        let c = { c with body = Fact (i, args) } in
        (List.concat_map (fun e -> solve s e c) envs, bound @ chosen)
    | body ->
        let vs =
          match body with
          | Fact (_, args) | No_fact (_, args) | Only (_, _, args) -> refs args
          | Compare (_, l, _, _, r) ->
              List.filter_map
                (function Var v | Name_of (v, _) -> Some v | Const _ -> None)
                [ l; r ]
          | Before (_, _, a, _, b) -> [ a; b ]
        in
        let chosen = unbound bound vs in
        ( List.concat_map
            (fun e -> solve s e c)
            (List.fold_left choose envs chosen),
          bound @ chosen )
  in
  let envs, bound = List.fold_left step ([ [] ], []) cs in
  List.fold_left choose envs (unbound bound (List.map fst each))
  |> List.map (fun e ->
      List.map (fun (v, _) -> (v, List.assoc v e)) each
      @ List.filter (fun (v, _) -> not (List.mem_assoc v each)) e)

(** Every way that plain facts, of [Ref] and [Lit] only, hold together. A name
    without a thing is given one: any that [accept] lets it have. *)
let solve_facts ?(accept = fun _ _ -> true) (s : store) (envs : env list) cs =
  let fit env args row =
    List.fold_left2
      (fun env arg v ->
        Option.bind env (fun env ->
            match arg with
            | Lit w -> if w = v then Some env else None
            | Ref x -> (
                match List.assoc_opt x env with
                | Some w -> if w = v then Some env else None
                | None -> if accept x v then Some (env @ [ (x, v) ]) else None)
            | _ -> None))
      (Some env) args row
  in
  List.fold_left
    (fun envs c ->
      match c.body with
      | Fact (i, args) ->
          List.concat_map
            (fun env ->
              List.filter_map (fit env args) (candidates s env i args))
            envs
      | _ -> [])
    envs cs
  |> List.sort_uniq compare

(** A thing in quotes; a value as it is written. *)
let shown w =
  let whole k =
    match Value.scan k with
    | Some f -> w <> "" && f w 0 = Some (String.length w)
    | None -> false
  in
  if List.exists whole Value.built_in then w else quoted w

(** The line as written, with each name that has a thing replaced by it. *)
let render (env : env) text =
  let b = Buffer.create 64 in
  let n = String.length text in
  let rec go i =
    if i < n then
      match (text.[i], String.index_from_opt text i '}') with
      | '{', Some j -> (
          let inside = String.sub text (i + 1) (j - i - 1) in
          let var, k = cut_slot inside in
          let v = Option.value var ~default:k in
          let some =
            let t = Words.lower (Buffer.contents b) in
            String.ends_with ~suffix:"some " t
            || String.ends_with ~suffix:"no " t
          in
          match List.find_opt (fun (x, _) -> Words.same x v) env with
          | Some (_, w) when not some ->
              Buffer.add_string b (shown w);
              go (j + 1)
          | _ ->
              Buffer.add_string b ("{" ^ inside ^ "}");
              go (j + 1))
      | c, _ ->
          Buffer.add_char b c;
          go (i + 1)
  in
  go 0;
  Buffer.contents b
