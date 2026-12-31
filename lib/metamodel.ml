(** A metamodel: the kinds of thing its models are made of, and the forms of
    fact that can hold of them. What must hold of the facts is in [Rule]. *)

type kind = {
  singular : string;
  plural : string;
  nameless : bool;  (** its things have a label in a document, and no name *)
}

type slot = { var : string; kind : string }
(** [{a: field}] has the name [a]; [{field}] has the name [field]. *)

type limit = At_most | Exactly

type form = {
  line : int;
  written : string;
  yes : Phrase.t;  (** each slot holding its kind *)
  no : Phrase.t option;
  slots : slot list;
  about : string;
  limits : (limit * int) list;  (** by the place of the slot *)
  no_circles : bool;
      (** of two slots of one kind: following it never leads back *)
  in_order : bool;
      (** of two slots for things: those in the first keep, within the one in
          the second, the order in which a model lists them *)
  called : string option;  (** read and kept; not used yet *)
}

type t = {
  name : string;
  about : string;
  kinds : kind list;
  values : (string * string list) list;
      (** kinds of value that are one of a list of words *)
  forms : form list;
}

(** A kind's name as the metamodel writes it. *)
let kind_of m s =
  List.find_map
    (fun k -> if Words.same k.singular s then Some k.singular else None)
    m.kinds

let value_of m s =
  List.find_opt (Words.same s) (Value.built_in @ List.map fst m.values)

let is_value m k = value_of m k <> None

let nameless m k =
  List.exists (fun x -> x.nameless && Words.same x.singular k) m.kinds

(** The facts that keep an order of the things of a kind, by their places. *)
let orders m k =
  List.mapi (fun i f -> (i, f)) m.forms
  |> List.filter_map (fun (i, f) ->
      if f.in_order && (List.hd f.slots).kind = k then Some i else None)

(** Why [the name of {v}] cannot be asked for, if it cannot. *)
let no_name m v k =
  if kind_of m k = None then
    Some (Printf.sprintf "{%s} is %s, a value, and has no name." v (Words.a k))
  else if nameless m k then
    Some
      (Printf.sprintf "{%s} is %s, and %s is among the nameless kinds of %s." v
         (Words.a k) k m.name)
  else None

let words_of m k = List.assoc_opt k m.values

(** What is written between the braces of a slot: a name, if it has one, and a
    kind. *)
let cut_slot s =
  match String.index_opt s ':' with
  | None -> (None, String.trim s)
  | Some i ->
      ( Some (String.trim (String.sub s 0 i)),
        String.trim (String.sub s (i + 1) (String.length s - i - 1)) )

let how_written m k =
  match words_of m k with
  | Some ws -> Printf.sprintf "It is one of: %s." (String.concat ", " ws)
  | None -> Value.written k

(** The plural of a kind of thing. *)
let plural (m : t) k =
  match List.find_opt (fun (x : kind) -> x.singular = k) m.kinds with
  | Some x -> x.plural
  | None -> k ^ "s"
