(** Names in the styles that text formats ask for. A name is cut into words at
    whatever is not a letter or a digit, and where a small letter meets a
    capital. Letters outside ASCII are kept as they are. *)

type t = Camel | Pascal | Snake

let all =
  [ ("camelCase", Camel); ("PascalCase", Pascal); ("snake_case", Snake) ]

let words s =
  let small c = c >= 'a' && c <= 'z' and capital c = c >= 'A' && c <= 'Z' in
  let kept c = small c || capital c || (c >= '0' && c <= '9') || c >= '\128' in
  let words = ref [] and b = Buffer.create 16 in
  let cut () =
    if Buffer.length b > 0 then words := Buffer.contents b :: !words;
    Buffer.clear b
  in
  String.iteri
    (fun i c ->
      if (not (kept c)) || (capital c && i > 0 && small s.[i - 1]) then cut ();
      if kept c then Buffer.add_char b c)
    s;
  cut ();
  List.rev_map Words.lower !words

let apply style s =
  match (style, words s) with
  | Snake, ws -> String.concat "_" ws
  | Pascal, ws -> String.concat "" (List.map String.capitalize_ascii ws)
  | Camel, [] -> ""
  | Camel, w :: ws -> String.concat "" (w :: List.map String.capitalize_ascii ws)

(** A text cut from the style after it: [the name of {r} in PascalCase]. *)
let cut text : string * t option =
  List.find_map
    (fun (name, style) ->
      let ending = " in " ^ name in
      if String.ends_with ~suffix:ending text then
        Some
          ( String.sub text 0 (String.length text - String.length ending),
            Some style )
      else None)
    all
  |> Option.value ~default:(text, None)
