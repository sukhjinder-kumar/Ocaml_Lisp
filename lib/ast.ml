type expr =
  | Number of float
  | Symbol of string
  | String of string
  | List of expr list
  | Bool of bool

type value =
  | VNumber of float
  | VSymbol of string
  | VString of string
  | VList of value list
  | VBool of bool
  | VPrimitive of (value list -> value)
  | VClosure of string list * expr * env
and env = (string * value) list

let rec string_of_value = function
  | VNumber n -> if Float.is_integer n then string_of_int (int_of_float n) else string_of_float n
  | VSymbol s -> s
  | VString s -> "\"" ^ s ^ "\""
  | VList l -> "(" ^ (String.concat " " (List.map string_of_value l)) ^ ")"
  | VBool b -> if b then "#t" else "#f"
  | VPrimitive _ -> "<primitive>"
  | VClosure _ -> "<closure>"
