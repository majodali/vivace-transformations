let usage =
  "transform: metamodels, and models checked against them\n\n\
  \  transform check FILE   check a metamodel (NAME.domain) or a model \
   (NAME.model)\n\n\
   A model's `metamodel: NAME` is the file NAME.domain beside it.\n\n\
   Exit codes: 0 when sound, 1 when there are problems, 2 when something could\n\
   not be read.\n"

let read_file path =
  match In_channel.with_open_bin path In_channel.input_all with
  | s -> Ok s
  | exception Sys_error m -> Error m

let () =
  match List.tl (Array.to_list Sys.argv) with
  | [ "check"; file ] ->
      let code, out = Transform.Report.check ~read_file file in
      print_string out;
      exit code
  | [] | [ "help" ] | [ "--help" ] -> print_string usage
  | _ ->
      prerr_string usage;
      exit 2
