{
open Parser
}

let digit = ['0'-'9']
let alpha = ['a'-'z' 'A'-'Z' '+' '-' '*' '/' '>' '<' '=' '?' '!' '_']
let symbol = alpha (alpha | digit)*

rule token = parse
  | [' ' '\t' '\n' '\r'] { token lexbuf }
  | '(' { LPAREN }
  | ')' { RPAREN }
  | "#t" { BOOL true }
  | "#f" { BOOL false }
  | '-'? digit+ ('.' digit*)? as n { NUMBER (float_of_string n) }
  | '"' ([^ '"']* as s) '"' { STRING s }
  | symbol as s { SYMBOL s }
  | eof { EOF }
