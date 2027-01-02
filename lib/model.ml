(** A model: things of the kinds of a metamodel, and the facts that hold of
    them. It is complete: what is not stated is not so. A thing has a label, by
    which the document speaks of it, and a name, which is the label unless
    another is given. *)

open Metamodel

type thing = { kind : string; label : string; name : string }

type t = {
  name : string;
  of_ : string;  (** the metamodel's name *)
  about : string;
  things : thing list;
  facts : (int * string list) list;
      (** a form of the metamodel, and its slots *)
}

let sprintf = Printf.sprintf
let quoted = Words.quoted

let labels things kind =
  List.filter_map
    (fun (t : thing) -> if t.kind = kind then Some t.label else None)
    things

let store (m : t) : Condition.store =
  let rows = Hashtbl.create 16 in
  List.iter
    (fun (i, r) ->
      Hashtbl.replace rows i
        (r :: Option.value (Hashtbl.find_opt rows i) ~default:[]))
    (List.rev m.facts);
  let by_slot = Hashtbl.create 16 and names = Hashtbl.create 64 in
  List.iter
    (fun (t : thing) -> Hashtbl.replace names (t.kind, t.label) t.name)
    m.things;
  let places = Hashtbl.create 64 in
  List.iteri
    (fun n (t : thing) -> Hashtbl.replace places (t.kind, t.label) n)
    m.things;
  let slot i at =
    match Hashtbl.find_opt by_slot (i, at) with
    | Some table -> table
    | None ->
        let table = Hashtbl.create 64 in
        List.iter
          (fun r ->
            let v = List.nth r at in
            Hashtbl.replace table v
              (r :: Option.value (Hashtbl.find_opt table v) ~default:[]))
          (List.rev (Option.value (Hashtbl.find_opt rows i) ~default:[]));
        Hashtbl.replace by_slot (i, at) table;
        table
  in
  {
    things = labels m.things;
    name_of = (fun kind label -> Hashtbl.find names (kind, label));
    place = (fun kind label -> Hashtbl.find places (kind, label));
    rows = (fun i -> Option.value (Hashtbl.find_opt rows i) ~default:[]);
    rows_with =
      (fun i at v -> Option.value (Hashtbl.find_opt (slot i at) v) ~default:[]);
  }

(** Which thing comes right after which in what keeps an order: their kind, and
    the two. *)
let following (mm : Metamodel.t) (m : t) : (string * string * string) list =
  let s = store m in
  List.concat
    (List.mapi
       (fun i (f : form) ->
         if not f.in_order then []
         else
           let kind = (List.hd f.slots).kind in
           let last = Hashtbl.create 16 in
           s.rows i
           |> List.map (function
             | [ x; within ] -> (s.place kind x, x, within)
             | _ -> assert false)
           |> List.sort compare
           |> List.filter_map (fun (_, x, within) ->
               let before = Hashtbl.find_opt last within in
               Hashtbl.replace last within x;
               Option.map (fun b -> (kind, b, x)) before))
       mm.forms)

(** {1 Reading} *)

(** The metamodel a model names, found before the model is read. *)
let metamodel_named text =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes -> (
      match
        List.find_map
          (fun (n : Source.node) ->
            match Words.key n.text with
            | Some ("metamodel", v) when v <> "" -> Some v
            | _ -> None)
          nodes
      with
      | Some v -> Ok v
      | None -> Error (1, "A model names its metamodel: `metamodel: NAME`."))

type index = {
  labelled : (string * string, string) Hashtbl.t;
      (** by kind, and label in small letters *)
  before : char list;  (** what can stand just before a slot, *)
  after : char list;  (** and just after one *)
  longest : int;  (** of the labels *)
}
(** The labels of some things, for finding those that a sentence speaks of
    without trying each. *)

let index (mm : Metamodel.t) things =
  let labelled = Hashtbl.create 64 in
  List.iter
    (fun (t : thing) ->
      Hashtbl.add labelled (t.kind, Words.lower t.label) t.label)
    things;
  let rec around (before, after) = function
    | Phrase.Text t :: (Phrase.Slot _ :: _ as rest) ->
        around
          (Char.lowercase_ascii t.[String.length t - 1] :: before, after)
          rest
    | Phrase.Slot _ :: (Phrase.Text t :: _ as rest) ->
        around (before, Char.lowercase_ascii t.[0] :: after) rest
    | _ :: rest -> around (before, after) rest
    | [] -> (before, after)
  in
  let before, after =
    List.fold_left
      (fun acc f -> List.fold_left around acc (f.yes :: Option.to_list f.no))
      ([], []) mm.forms
  in
  {
    labelled;
    before = List.sort_uniq compare before;
    after = List.sort_uniq compare after;
    longest =
      List.fold_left
        (fun n (t : thing) -> max n (String.length t.label))
        0 things;
  }

(** The labels of a kind that stand in a text where a slot could be. *)
let labels_in index text =
  let lower = Words.lower text in
  let n = String.length text in
  let places p = List.filter p (List.init (n + 1) Fun.id) in
  let starts = places (fun i -> i = 0 || List.mem lower.[i - 1] index.before) in
  let stops = places (fun i -> i = n || List.mem lower.[i] index.after) in
  let pieces =
    List.concat_map
      (fun i ->
        List.filter_map
          (fun j ->
            if j > i && j - i <= index.longest then
              Some (String.sub lower i (j - i))
            else None)
          stops)
      starts
    |> List.sort_uniq compare
  in
  fun kind ->
    List.concat_map (fun p -> Hashtbl.find_all index.labelled (kind, p)) pieces

(** One fact, of things that are listed. [it] is a kind and a label: the thing
    that the word stands for. *)
let read_fact ?it ?index:i (mm : Metamodel.t) things text :
    (int * string list, string) result =
  let names k =
    match words_of mm k with
    | Some ws -> ws
    | None -> (
        labels things k
        @ match it with Some (k', _) when k' = k -> [ "it" ] | _ -> [])
  in
  let fits_slot k w =
    match Value.scan k with
    | Some f -> f w 0 = Some (String.length w)
    | None -> List.exists (Words.same w) (names k)
  in
  let text = Phrase.normalise text in
  let index = match i with Some i -> i | None -> index mm things in
  let here = labels_in index text in
  let here k =
    match words_of mm k with
    | Some ws -> ws
    | None -> (
        here k @ match it with Some (k', _) when k' = k -> [ "it" ] | _ -> [])
  in
  let matches p = Phrase.match_all ~scan:Value.scan p ~names:here text in
  let readings =
    List.concat
      (List.mapi
         (fun i f ->
           List.map
             (fun args ->
               ( i,
                 List.map2
                   (fun (s : slot) a ->
                     match it with
                     | Some (k, label) when k = s.kind && Words.same a "it" ->
                         label
                     | _ ->
                         if s.kind = "number" then Value.canon_number a else a)
                   f.slots args ))
             (matches f.yes))
         mm.forms)
    |> List.sort_uniq compare
  in
  let denied =
    Words.starts Condition.outer_denial text
    || List.exists
         (fun f -> match f.no with Some p -> matches p <> [] | None -> false)
         mm.forms
  in
  match readings with
  | _ when denied && List.length readings = 0 ->
      Error
        (sprintf
           "%s denies a fact. A model is complete: what is not stated is not \
            so. Leave the line out."
           (quoted text))
  | [ r ] when not denied -> Ok r
  | _ :: _ ->
      Error
        (sprintf
           "%s can be read in more than one way, and nothing is chosen between \
            them. Change what one of the things is called here."
           (quoted text))
  | [] -> (
      let loose =
        List.filter_map
          (fun f ->
            Option.map
              (List.filter (fun (k, w) -> not (fits_slot k w)))
              (Phrase.match_loose f.yes text))
          mm.forms
        |> List.filter (fun bad -> bad <> [])
        |> List.stable_sort (fun a b -> compare (List.length a) (List.length b))
      in
      match loose with
      | ((k, w) :: _) :: _ ->
          Error
            (if is_value mm k then
               sprintf "In %s: %s is not a %s. %s" (quoted text) (quoted w) k
                 (how_written mm k)
             else
               let all = names k in
               let plural =
                 (List.find (fun x -> x.singular = k) mm.kinds).plural
               in
               sprintf "In %s: %s is not one of this model's %s (%s)."
                 (quoted text) (quoted w) plural
                 (if all = [] then "it has none" else String.concat ", " all))
      | _ ->
          let near = Condition.closest mm text in
          Error
            (sprintf "%s is not a fact of %s.%s" (quoted text) mm.name
               (if near = [] then ""
                else " Closest: " ^ String.concat "; " near ^ ".")))

let read (mm : Metamodel.t) text :
    (t * (int * string) list, int * string) result =
  match Source.parse text with
  | exception Source.Error (line, s) -> Error (line, s)
  | nodes ->
      let problems = ref [] in
      let problem line s = problems := !problems @ [ (line, s) ] in
      let name = ref None and about = ref None and of_ = ref None in
      let things = ref [] and facts = ref [] in
      let listed = Hashtbl.create 64 and stated = Hashtbl.create 64 in
      let once line what r v =
        if !r <> None then
          problem line (sprintf "`%s:` is said twice. It is said once." what);
        r := Some v
      in
      let thing line kind s =
        let s = Phrase.normalise s in
        let marker = " named \"" in
        let n = String.length s and k = String.length marker in
        let rec find i =
          if i + k > n then None
          else if Words.lower (String.sub s i k) = marker then Some i
          else find (i + 1)
        in
        let read =
          match find 0 with
          | None -> if String.contains s '"' then None else Some (s, s)
          | Some i -> (
              let name = String.sub s (i + k) (n - i - k) in
              let l = String.length name in
              match String.index_opt name '"' with
              | Some j when j = l - 1 && j > 0 ->
                  Some (String.trim (String.sub s 0 i), String.sub name 0 j)
              | _ -> None)
        in
        match read with
        | None | Some ("", _) ->
            problem line
              (sprintf
                 "I can't read %s as a thing. Write what this model calls it, \
                  and its name after that if it has another: `copy title named \
                  \"title\"`."
                 (quoted s))
        | Some (label, name) ->
            if Hashtbl.mem listed (kind, Words.lower label) then
              problem line
                (sprintf "The %s %s is listed twice." kind (quoted label))
            else (
              if nameless mm kind && name <> label then
                problem line
                  (sprintf
                     "%s is given a name, and %s is among the nameless kinds \
                      of %s. Leave out `named`."
                     (quoted label) kind mm.name);
              Hashtbl.replace listed (kind, Words.lower label) ();
              things := { kind; label; name } :: !things)
      in
      let sentences = ref [] in
      List.iter
        (fun (n : Source.node) ->
          match Words.key n.text with
          | Some ("model", v) when v <> "" -> once n.line "model" name v
          | Some ("metamodel", v) when v <> "" -> once n.line "metamodel" of_ v
          | Some ("about", v) -> once n.line "about" about v
          | Some ("facts", "") -> sentences := !sentences @ n.children
          | Some ("facts", _) ->
              problem n.line "Each fact goes on its own line, under `facts:`."
          | Some (p, v)
            when List.exists (fun k -> Words.same k.plural p) mm.kinds ->
              let k = List.find (fun k -> Words.same k.plural p) mm.kinds in
              List.iter (thing n.line k.singular) (Words.commas v);
              List.iter
                (fun (c : Source.node) ->
                  (match c.children with
                  | g :: _ -> problem g.line "Nothing belongs under this line."
                  | [] -> ());
                  match Words.commas c.text with
                  | [ one ] -> thing c.line k.singular one
                  | _ ->
                      problem c.line
                        (sprintf
                           "%s could be one thing or several. Beneath `%s:` \
                            each thing has its own line, without a comma."
                           (quoted c.text) k.plural))
                n.children
          | _ ->
              problem n.line
                (sprintf
                   "I don't understand %s at the top of a model of %s. The top \
                    can hold: %s."
                   (quoted n.text) mm.name
                   (String.concat ", "
                      (List.map
                         (fun w -> "`" ^ w ^ ":`")
                         ([ "model"; "metamodel"; "about" ]
                         @ List.map (fun k -> k.plural) mm.kinds
                         @ [ "facts" ])))))
        nodes;
      if !name = None then
        problem 1 "A model starts with its name: `model: NAME`.";
      let things = List.rev !things in
      let index = index mm things in
      let fact (n : Source.node) =
        (match n.children with
        | g :: _ -> problem g.line "Nothing belongs under this line."
        | [] -> ());
        match read_fact ~index mm things n.text with
        | Error e -> problem n.line e
        | Ok r when Hashtbl.mem stated r ->
            problem n.line
              (sprintf "%s is stated twice." (quoted (Phrase.normalise n.text)))
        | Ok r ->
            Hashtbl.replace stated r ();
            facts := r :: !facts
      in
      List.iter fact !sentences;
      Ok
        ( {
            name = Option.value !name ~default:"";
            of_ = mm.name;
            about = Option.value !about ~default:"";
            things;
            facts = List.rev !facts;
          },
          !problems )

(** {1 Writing} *)

(** The model as a document, which reads back as the same model. *)
let print (mm : Metamodel.t) (m : t) : string =
  let b = Buffer.create 1024 in
  Printf.bprintf b "model: %s\nmetamodel: %s\n" m.name m.of_;
  if m.about <> "" then Printf.bprintf b "about: %s\n" m.about;
  List.iter
    (fun (k : kind) ->
      let mine =
        List.filter (fun (t : thing) -> t.kind = k.singular) m.things
      in
      if mine <> [] then (
        Printf.bprintf b "\n%s:\n" k.plural;
        List.iter
          (fun (t : thing) ->
            Printf.bprintf b "  %s%s\n" t.label
              (if t.name = t.label then "" else sprintf " named \"%s\"" t.name))
          mine))
    mm.kinds;
  if m.facts <> [] then (
    Printf.bprintf b "\nfacts:\n";
    List.iter
      (fun (i, args) ->
        Printf.bprintf b "  %s\n" (Phrase.render (List.nth mm.forms i).yes args))
      m.facts);
  Buffer.contents b

(** {1 Checking} *)

type failure = { says : string; of_what : string list }
(** What does not hold, and the things and values it speaks of. *)

(** What breaks the limits of the facts: `at most one`, `exactly one`. *)
let limit_failures (mm : Metamodel.t) (m : t) : failure list =
  let s = store m in
  let without i l = List.filteri (fun j _ -> j <> i) l in
  List.concat
    (List.mapi
       (fun fi f ->
         let rows = s.rows fi in
         List.concat_map
           (fun (l, at) ->
             let slot = List.nth f.slots at in
             let others = without at f.slots in
             let keys =
               match (l, others) with
               | Exactly, [] -> [ [] ]
               | Exactly, [ o ] -> List.map (fun x -> [ x ]) (s.things o.kind)
               | _ -> List.sort_uniq compare (List.map (without at) rows)
             in
             let limit =
               match l with
               | At_most -> "at most one"
               | Exactly -> "exactly one"
             in
             List.filter_map
               (fun key ->
                 let found =
                   List.filter_map
                     (fun r ->
                       if without at r = key then Some (List.nth r at) else None)
                     rows
                 in
                 let n = List.length found in
                 if n = 1 || (n = 0 && l = At_most) then None
                 else
                   let who =
                     if key = [] then ""
                     else
                       sprintf "For %s: "
                         (Words.and_list
                            (List.map2
                               (fun (o : slot) k ->
                                 sprintf "the %s %s" o.kind (quoted k))
                               others key))
                   in
                   Some
                     {
                       of_what = key @ found;
                       says =
                         sprintf "%s`%s` has %s {%s}, and here it has %s." who
                           f.written limit slot.var
                           (if n = 0 then "none"
                            else
                              sprintf "%d: %s" n
                                (Words.and_list
                                   (List.map Condition.shown found)));
                     })
               keys)
           f.limits)
       mm.forms)

(** The circles in facts that have `no circles`, each told once. *)
let circle_failures (mm : Metamodel.t) (m : t) : failure list =
  let s = store m in
  let circles f rows =
    let next = Hashtbl.create 64 and state = Hashtbl.create 64 in
    List.iter
      (function
        | [ a; b ] ->
            Hashtbl.replace next a
              (Option.value (Hashtbl.find_opt next a) ~default:[] @ [ b ])
        | _ -> ())
      rows;
    let found = ref [] in
    let rec since x = function
      | [] -> []
      | y :: _ when y = x -> [ y ]
      | y :: path -> y :: since x path
    in
    (* [path] is how we came to [x], the last first. *)
    let rec visit path x =
      match Hashtbl.find_opt state x with
      | Some `Done -> ()
      | Some `Open -> found := !found @ [ List.rev (since x path) ]
      | None ->
          Hashtbl.replace state x `Open;
          List.iter
            (visit (x :: path))
            (Option.value (Hashtbl.find_opt next x) ~default:[]);
          Hashtbl.replace state x `Done
    in
    List.iter (function a :: _ -> visit [] a | [] -> ()) rows;
    List.map
      (fun circle ->
        let steps =
          List.map2
            (fun a b -> Phrase.render f.yes [ a; b ])
            circle
            (List.tl circle @ [ List.hd circle ])
        in
        {
          of_what = circle;
          says =
            sprintf "`%s` has no circles, and here one leads back: %s."
              f.written (String.concat "; " steps);
        })
      !found
  in
  List.concat
    (List.mapi
       (fun i f -> if f.no_circles then circles f (s.rows i) else [])
       mm.forms)

(** What breaks the constraints, each with the things that break it. *)
let rule_failures (rules : Rule.t list) (m : t) : failure list =
  let s = store m in
  List.concat_map
    (fun (r : Rule.t) ->
      List.map
        (fun (f : Rule.failure) ->
          let names =
            List.map
              (fun (v, w) -> sprintf "{%s} is %s" v (Condition.shown w))
              f.env
          in
          {
            of_what = List.map snd f.env;
            says =
              sprintf "%s%s%s: %s." (quoted r.name)
                (if names = [] then " fails"
                 else " fails where " ^ Words.and_list names)
                (if f.both_ways then " (and the other way round)" else "")
                (String.concat "; " f.why);
          })
        (Rule.failures s r))
    rules

let failures (c : Metamodel.t) (rules : Rule.t list) (m : t) : failure list =
  limit_failures c m @ circle_failures c m @ rule_failures rules m
