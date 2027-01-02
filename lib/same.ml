(** Whether two models of one metamodel say the same, whatever each calls its
    things: whether the things of one can be paired with those of the other, of
    the same kind and name, so that the same facts hold.

    Things are sorted into classes by kind and name, and then, again and again,
    by the classes of what their facts connect them to. Where a class still has
    several, each pairing is tried. *)

type thing = int * string * string
(** Which model, kind and label. *)

let models_things ms : thing list =
  List.concat
    (List.mapi
       (fun i (m : Model.t) ->
         List.map (fun (t : Model.thing) -> (i, t.kind, t.label)) m.things)
       ms)

type verdict =
  | Same
  | Unmatched of Model.thing list * Model.thing list
      (** what each has with no equal in the other *)
  | No_pairing of Model.thing list
      (** things of the first that look alike, and that no pairing fits *)
  | Facts_differ  (** facts of no thing at all *)

let compare_models (mm : Metamodel.t) (a : Model.t) (b : Model.t) : verdict =
  (* That one thing comes right after another, where a fact keeps an order, is
     as good as a fact of the two. One for each kind stands after the others. *)
  let facts_known = List.length mm.forms in
  let ordered =
    List.filter_map
      (fun (f : Metamodel.form) ->
        if f.in_order then Some (List.hd f.slots).kind else None)
      mm.forms
    |> List.sort_uniq compare
  in
  let with_order (m : Model.t) =
    let nth k = Option.get (List.find_index (( = ) k) ordered) + facts_known in
    {
      m with
      facts =
        m.facts
        @ List.map (fun (k, x, y) -> (nth k, [ x; y ])) (Model.following mm m);
    }
  in
  let ms = [ with_order a; with_order b ] in
  let all = models_things ms in
  let kinds i =
    if i >= facts_known then
      let k = List.nth ordered (i - facts_known) in
      [ k; k ]
    else
      List.map
        (fun (s : Metamodel.slot) -> s.kind)
        (List.nth mm.forms i : Metamodel.form).slots
  in
  let is_thing k = not (Metamodel.is_value mm k) in
  (* The facts that speak of each thing. *)
  let about = Hashtbl.create 64 in
  List.iteri
    (fun i (m : Model.t) ->
      List.iter
        (fun ((f, args) as fact) ->
          List.map2 (fun k v -> (k, v)) (kinds f) args
          |> List.filter (fun (k, _) -> is_thing k)
          |> List.sort_uniq compare
          |> List.iter (fun (k, v) -> Hashtbl.add about (i, k, v) fact))
        m.facts)
    ms;
  (* A fact with each thing given by its class. *)
  let classed colour i (f, args) =
    ( f,
      List.map2
        (fun k v ->
          if is_thing k then string_of_int (Hashtbl.find colour (i, k, v))
          else v)
        (kinds f) args )
  in
  let number keyed =
    let keys = List.sort_uniq compare (List.map snd keyed) in
    let index = Hashtbl.create 64 and colour = Hashtbl.create 64 in
    List.iteri (fun n k -> Hashtbl.replace index k n) keys;
    List.iter
      (fun (t, k) -> Hashtbl.replace colour t (Hashtbl.find index k))
      keyed;
    (colour, List.length keys)
  in
  let refine colour =
    number
      (List.map
         (fun ((i, k, l) as t) ->
           let said =
             List.map
               (fun (f, args) ->
                 ( List.map2 (fun k' v -> k' = k && v = l) (kinds f) args,
                   classed colour i (f, args) ))
               (Hashtbl.find_all about t)
             |> List.sort compare
           in
           (t, (Hashtbl.find colour t, said)))
         all)
  in
  let members colour i c =
    List.filter (fun ((j, _, _) as t) -> i = j && Hashtbl.find colour t = c) all
  in
  (* How many of each model are in each class. *)
  let counts colour n =
    let c = Array.make_matrix 2 n 0 in
    List.iter
      (fun ((i, _, _) as t) ->
        let k = Hashtbl.find colour t in
        c.(i).(k) <- c.(i).(k) + 1)
      all;
    c
  in
  let uneven c n =
    List.filter (fun k -> c.(0).(k) <> c.(1).(k)) (List.init n Fun.id)
  in
  let things i colour cs =
    List.concat_map (members colour i) cs
    |> List.map (fun (_, k, l) ->
        List.find
          (fun (t : Model.thing) -> t.kind = k && t.label = l)
          (List.nth ms i : Model.t).things)
  in
  let rec settle (colour, n) =
    let c = counts colour n in
    match uneven c n with
    | _ :: _ as cs -> Unmatched (things 0 colour cs, things 1 colour cs)
    | [] -> (
        let colour', n' = refine colour in
        if n' > n then settle (colour', n')
        else
          match List.find_opt (fun k -> c.(0).(k) > 1) (List.init n Fun.id) with
          | None ->
              let facts i =
                List.sort compare
                  (List.map (classed colour i) (List.nth ms i : Model.t).facts)
              in
              if facts 0 = facts 1 then Same else Facts_differ
          | Some c ->
              let one = List.hd (members colour 0 c) in
              let fits other =
                let colour = Hashtbl.copy colour in
                Hashtbl.replace colour one n;
                Hashtbl.replace colour other n;
                settle (colour, n + 1) = Same
              in
              if List.exists fits (members colour 1 c) then Same
              else No_pairing (things 0 colour [ c ]))
  in
  settle
    (number
       (List.map
          (fun ((i, k, l) as t) ->
            let name =
              if Metamodel.nameless mm k then ""
              else
                (List.find
                   (fun (t : Model.thing) -> t.kind = k && t.label = l)
                   (List.nth ms i : Model.t).things)
                  .name
            in
            (t, (k, name)))
          all))
