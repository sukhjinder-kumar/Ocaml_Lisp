%{
open Ast
%}

%token <float> NUMBER
%token <string> SYMBOL
%token <string> STRING
%token <bool> BOOL
%token LPAREN RPAREN
%token EOF

%start <Ast.expr> prog
%%

prog:
  | e = expr; EOF { e }

expr:
  | n = NUMBER { Number n }
  | s = SYMBOL { Symbol s }
  | s = STRING { String s }
  | b = BOOL   { Bool b }
  | LPAREN; l = list(expr); RPAREN { List l }
