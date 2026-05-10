open Lispy

let test_eval env expr expected =
  let lexbuf = Lexing.from_string expr in
  let e = Parser.prog Lexer.token lexbuf in
  let result = Eval.eval env e in
  let got = Ast.string_of_value result in
  if got <> expected then (
    Printf.printf "Test failed: %s\n  expected: %s\n  got:      %s\n" expr expected got;
    exit 1
  )

let () =
  let env = ref Eval.primitives in
  test_eval env "(+ 1 2)" "3";
  test_eval env "(- 10 5)" "5";
  test_eval env "(* 2 3)" "6";
  test_eval env "(/ 10 2)" "5";
  test_eval env "(= 1 1)" "#t";
  test_eval env "(= 1 2)" "#f";
  test_eval env "(if #t 1 2)" "1";
  test_eval env "(if #f 1 2)" "2";
  test_eval env "(define x 10)" "10";
  test_eval env "x" "10";
  test_eval env "(let ((y 20)) (+ x y))" "30";
  test_eval env "(let ((f (lambda (n) (* n 2)))) (f 5))" "10";
  test_eval env "(list 1 2 3)" "(1 2 3)";
  test_eval env "(car (list 1 2 3))" "1";
  test_eval env "(cdr (list 1 2 3))" "(2 3)";
  test_eval env "(cons 0 (list 1 2))" "(0 1 2)";
  test_eval env "(null? (list))" "#t";
  test_eval env "(null? (list 1))" "#f";
  print_endline "All tests passed!"
