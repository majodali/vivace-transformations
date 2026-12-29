(** Two inputs made into one. Each has a word, which is put before its kinds:
    with [old: garden] and [new: garden] there are old beds and new beds. The
    facts keep their words, and the kinds in their slots say which input they
    are of. So whatever reads or runs a transformation sees one metamodel and
    one model. *)

type input =
  | One of string
  | Two of (string * string) * (string * string)
      (** a word and a name, twice *)

let sprintf = Printf.sprintf
let quoted = Words.quoted

(** What follows [key:], and the line it is on: a name, or beneath it two words
    each with a name. [None] if there is neither. *)
let read key (nodes : Source.node list) :
    (int * input, int * string) result option =
  let side (n : Source.node) =
    match Words.key n.text with
    | Some (w, v) when v <> "" && n.children = [] ->
        if String.for_all (fun c -> c >= 'a' && c <= 'z') w && w <> "" then
          Ok (w, v)
        else
          Error
            ( n.line,
              sprintf
                "%s is not one word of letters. The word is put before the \
                 kinds of its input, as in `{old bed}`."
                (quoted w) )
    | _ ->
        Error
          ( n.line,
            sprintf
              "I can't read %s. Under `%s:` goes a word for each input, and \
               its name: `old: NAME`."
              (quoted n.text) key )
  in
  List.find_map
    (fun (n : Source.node) ->
      match (Words.key n.text, n.children) with
      | Some (k, v), _ when k = key && v <> "" -> Some (Ok (n.line, One v))
      | Some (k, ""), (_ :: _ as sides) when k = key ->
          Some
            (match List.map side sides with
            | [ Ok (a, _); Ok (b, _) ] when a = b ->
                Error (n.line, sprintf "Both inputs are called %s." (quoted a))
            | [ Ok a; Ok b ] -> Ok (n.line, Two (a, b))
            | read -> (
                match
                  List.find_map
                    (function Error e -> Some e | Ok _ -> None)
                    read
                with
                | Some e -> Error e
                | None ->
                    Error
                      ( n.line,
                        sprintf
                          "Two inputs go under `%s:`, not %d. One is written \
                           on the line itself: `%s: NAME`."
                          key (List.length sides) key )))
      | _ -> None)
    nodes

let before word s = word ^ " " ^ s
let both (w, a) (w', b) = before w a ^ " and " ^ before w' b

(** The kinds and facts of a metamodel, with a word before each kind of thing.
*)
let marked word (m : Metamodel.t) =
  let kind k = if Metamodel.is_value m k then k else before word k in
  let slot (s : Metamodel.slot) =
    Metamodel.
      {
        var = (if s.var = s.kind then kind s.var else s.var);
        kind = kind s.kind;
      }
  in
  let phrase =
    List.map (function
      | Phrase.Slot k -> Phrase.Slot (kind k)
      | Phrase.Text _ as t -> t)
  in
  let form (f : Metamodel.form) =
    let slots = List.map slot f.slots in
    let written =
      Phrase.render f.yes
        (List.map
           (fun (s : Metamodel.slot) ->
             if s.var = s.kind then "{" ^ s.kind ^ "}"
             else sprintf "{%s: %s}" s.var s.kind)
           slots)
    in
    { f with written; yes = phrase f.yes; no = Option.map phrase f.no; slots }
  in
  ( List.map
      (fun (k : Metamodel.kind) ->
        {
          k with
          singular = before word k.singular;
          plural = before word k.plural;
        })
      m.kinds,
    List.map form m.forms )

(** The two metamodels as one. They share their kinds of value, so two of one
    name must have the same words. *)
let metamodel (w, (a : Metamodel.t)) (w', (b : Metamodel.t)) :
    (Metamodel.t, string) result =
  let kinds, forms = marked w a and kinds', forms' = marked w' b in
  let kinds = kinds @ kinds' in
  let values =
    a.values
    @ List.filter
        (fun (v, _) ->
          not (List.exists (fun (o, _) -> Words.same o v) a.values))
        b.values
  in
  let differs (v, ws) =
    List.exists
      (fun (o, ws') ->
        Words.same o v && List.sort compare ws <> List.sort compare ws')
      a.values
  in
  let is_kind (v, _) =
    List.exists (fun (k : Metamodel.kind) -> Words.same k.singular v) kinds
  in
  match (List.find_opt differs b.values, List.find_opt is_kind values) with
  | Some (v, _), _ ->
      Error
        (sprintf
           "%s is a kind of value in both %s and %s, with other words in each. \
            Two inputs share their kinds of value."
           (quoted v) a.name b.name)
  | None, Some (v, _) ->
      Error
        (sprintf
           "%s would be a kind of thing and a kind of value. Give the input \
            another word."
           (quoted v))
  | None, None ->
      Ok
        {
          name = both (w, a.name) (w', b.name);
          about = "";
          kinds;
          values;
          forms = forms @ forms';
        }

(** The two models as one of that metamodel. *)
let model (w, (a : Metamodel.t), (x : Model.t))
    (w', (b : Metamodel.t), (y : Model.t)) : Model.t =
  let things w (m : Model.t) =
    List.map
      (fun (t : Model.thing) -> { t with kind = before w t.kind })
      m.things
  in
  let first = List.length a.forms in
  {
    name =
      (if Words.same x.name y.name then both (w, x.name) (w', y.name)
       else x.name ^ " and " ^ y.name);
    of_ = both (w, a.name) (w', b.name);
    about = "";
    things = things w x @ things w' y;
    facts = x.facts @ List.map (fun (i, args) -> (first + i, args)) y.facts;
  }
