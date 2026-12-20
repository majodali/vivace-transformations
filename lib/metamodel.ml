(** A metamodel: the kinds of thing its models are made of, and the forms of
    fact that can hold of them. What must hold of the facts is in [Rule]. *)

type kind = { singular : string; plural : string }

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
