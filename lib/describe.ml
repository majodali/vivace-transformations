(** A metamodel as a model: what a domain document says, as things and facts of
    the metamodel `domain-model`. This is the input of a transformation from a
    domain model. *)

open Metamodel

(** The place of a sentence among the facts of [domain-model]. *)
let form (mm : Metamodel.t) written =
  match List.find_index (fun f -> f.written = written) mm.forms with
  | Some i -> i
  | None -> failwith ("domain-model has no fact " ^ written)

(** What a slot is called. Where a fact has two of one name, they are numbered
    by their place. *)
let slot_label (f : Metamodel.form) i =
  let s = List.nth f.slots i in
  let alike = List.filter (fun x -> Words.same x.var s.var) f.slots in
  let nth =
    List.length
      (List.filteri (fun j x -> j <= i && Words.same x.var s.var) f.slots)
  in
  if List.length alike = 1 then Printf.sprintf "%s of %s" s.var f.written
  else Printf.sprintf "%s %d of %s" s.var nth f.written

let model ~(domain_model : Metamodel.t) (c : Document.checked) : Model.t =
  let m = c.metamodel in
  let thing kind ?name label =
    Model.{ kind; label; name = Option.value name ~default:label }
  in
  let slots =
    List.concat_map
      (fun f -> List.mapi (fun i s -> (f, i, s, slot_label f i)) f.slots)
      m.forms
  in
  let used v = List.exists (fun (_, _, s, _) -> s.kind = v) slots in
  let is written = form domain_model written in
  let in_form = is "{slot} is in {fact form}"
  and takes = is "{slot} takes {kind}"
  and holds = is "{slot} holds {value kind}"
  and before = is "{a: slot} comes before {b: slot}"
  and single = is "{slot} is single"
  and required = is "{slot} is required" in
  {
    name = m.name;
    of_ = domain_model.name;
    about = m.about;
    things =
      List.map (fun (k : Metamodel.kind) -> thing "kind" k.singular) m.kinds
      @ List.map (thing "value kind")
          (List.filter used Value.built_in @ List.map fst m.values)
      @ List.map (fun f -> thing "fact form" f.written) m.forms
      @ List.map (fun (_, _, s, label) -> thing "slot" ~name:s.var label) slots;
    facts =
      List.concat_map
        (fun ((f : Metamodel.form), i, (s : Metamodel.slot), label) ->
          let limited l = List.mem (l, i) f.limits in
          let later =
            List.filteri (fun j _ -> j > i) f.slots
            |> List.mapi (fun j _ -> slot_label f (i + 1 + j))
          in
          [ (in_form, [ label; f.written ]) ]
          @ [
              ((if is_value m s.kind then holds else takes), [ label; s.kind ]);
            ]
          @ List.map (fun l -> (before, [ label; l ])) later
          @ (if limited At_most || limited Exactly then [ (single, [ label ]) ]
             else [])
          @ if limited Exactly then [ (required, [ label ]) ] else [])
        slots;
  }

(** What the document says that the model has no way to say. *)
let left_out (c : Document.checked) : string list =
  let m = c.metamodel in
  let n p = List.length (List.filter p m.forms) in
  let line k one many = if k = 0 then [] else [ Words.count k one many ] in
  line (List.length c.rules) "constraint" "constraints"
  @ line (List.length m.values) "list of words" "lists of words"
  @ line (n (fun f -> f.no <> None)) "`not so:` sentence" "`not so:` sentences"
  @ line (n (fun f -> f.no_circles)) "`no circles`" "`no circles`"
  @ line (n (fun f -> f.in_order)) "`in order`" "`in order`"
  @ line
      (List.length (List.filter (fun k -> k.nameless) m.kinds))
      "nameless kind" "nameless kinds"
  @ line (n (fun f -> f.called <> None)) "`called:` name" "`called:` names"
  @ line (n (fun f -> f.about <> "")) "`about:` of a fact" "`about:` of facts"
