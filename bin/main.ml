let usage =
  "transform: metamodels, models and transformations\n\n\
  \  transform check FILE   check a metamodel (NAME.domain), a model \
   (NAME.model),\n\
  \                         a transformation (NAME.transform) or a grammar\n\
  \                         (NAME.grammar)\n\
  \  transform describe FILE\n\
  \                         write a metamodel (NAME.domain) as a model of \
   domain-model\n\
  \  transform apply FILE   apply a transformation as NAME.apply says, and write\n\
  \                         the model it makes\n\
  \  transform print FILE GRAMMAR\n\
  \                         write a model as text, by a grammar: graphql,\n\
  \                         json, sql, sql-change, pg-dump, janusgraph,\n\
  \                         typescript, ocaml, typescript-types,\n\
  \                         ocaml-types, or the\n\
  \                         file GRAMMAR.grammar beside it\n\
  \  transform parse FILE GRAMMAR\n\
  \                         read a text as a model, by the same grammar\n\
  \  transform same FILE FILE\n\
  \                         whether two models say the same, whatever they call\n\
  \                         their things\n\n\
   A metamodel named in a document (`metamodel:`, `from:`, `to:`) is the file\n\
   NAME.domain beside it, or one the tool carries: domain-model, data-model,\n\
   graphql-schema, json-schema, json, sql-schema, sql-change,\n\
   pg-dump, graph-schema, client, types.\n\n\
   Exit codes: 0 when sound, 1 when there are problems, 2 when something could\n\
   not be read.\n"

let read_file path =
  match In_channel.with_open_bin path In_channel.input_all with
  | s -> Ok s
  | exception Sys_error m -> Error m

let finish (code, out) =
  print_string out;
  exit code

let () =
  match List.tl (Array.to_list Sys.argv) with
  | [ "check"; file ] ->
      finish (Transform.Report.check ~read_file ~exists:Sys.file_exists file)
  | [ "describe"; file ] -> finish (Transform.Report.describe ~read_file file)
  | [ "apply"; file ] ->
      finish (Transform.Report.apply ~read_file ~exists:Sys.file_exists file)
  | [ "print"; file; grammar ] ->
      finish
        (Transform.Report.print ~read_file ~exists:Sys.file_exists file grammar)
  | [ "parse"; file; grammar ] ->
      finish
        (Transform.Report.parse ~read_file ~exists:Sys.file_exists file grammar)
  | [ "same"; a; b ] ->
      finish (Transform.Report.same ~read_file ~exists:Sys.file_exists a b)
  | [] | [ "help" ] | [ "--help" ] -> print_string usage
  | _ ->
      prerr_string usage;
      exit 2
