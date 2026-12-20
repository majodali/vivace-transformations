let usage =
  "transform: metamodels, and models checked against them\n\n\
  \  transform check FILE   check a metamodel (NAME.domain) or a model \
   (NAME.model)\n\
  \  transform describe FILE\n\
  \                         write a metamodel (NAME.domain) as a model of \
   domain-model\n\n\
   A model's `metamodel: NAME` is the file NAME.domain beside it, or one the\n\
   tool carries: domain-model, data-model.\n\n\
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
  | [] | [ "help" ] | [ "--help" ] -> print_string usage
  | _ ->
      prerr_string usage;
      exit 2
