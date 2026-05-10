open Lispy

let rec repl env =
  print_string "lispy> ";
  flush stdout;
  try
    let line = read_line () in
    if line = "exit" then ()
    else
      let lexbuf = Lexing.from_string line in
      try
        let expr = Parser.prog Lexer.token lexbuf in
        let result = Eval.eval env expr in
        print_endline (Ast.string_of_value result);
        repl env
      with
      | Parser.Error ->
          print_endline "Parse error";
          repl env
      | Eval.EvalError msg ->
          print_endline ("Eval error: " ^ msg);
          repl env
      | Failure msg ->
          print_endline ("Error: " ^ msg);
          repl env
  with End_of_file -> ()

let () =
  let env = ref Eval.primitives in
  repl env
