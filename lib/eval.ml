open Ast

exception EvalError of string

let primitives = [
  ("+", VPrimitive (function 
    | [VNumber a; VNumber b] -> VNumber (a +. b) 
    | args -> raise (EvalError ("Invalid args for +: " ^ string_of_value (VList args)))));
  ("-", VPrimitive (function 
    | [VNumber a; VNumber b] -> VNumber (a -. b) 
    | _ -> raise (EvalError "Invalid args for -")));
  ("*", VPrimitive (function 
    | [VNumber a; VNumber b] -> VNumber (a *. b) 
    | _ -> raise (EvalError "Invalid args for *")));
  ("/", VPrimitive (function 
    | [VNumber a; VNumber b] -> VNumber (a /. b) 
    | _ -> raise (EvalError "Invalid args for /")));
  ("=", VPrimitive (function 
    | [VNumber a; VNumber b] -> VBool (a = b) 
    | _ -> raise (EvalError "Invalid args for =")));
  ("<", VPrimitive (function 
    | [VNumber a; VNumber b] -> VBool (a < b) 
    | _ -> raise (EvalError "Invalid args for <")));
  (">", VPrimitive (function 
    | [VNumber a; VNumber b] -> VBool (a > b) 
    | _ -> raise (EvalError "Invalid args for >")));
  ("cons", VPrimitive (function
    | [v; VList l] -> VList (v :: l)
    | _ -> raise (EvalError "cons expects a value and a list")));
  ("car", VPrimitive (function
    | [VList (h :: _)] -> h
    | _ -> raise (EvalError "car expects a non-empty list")));
  ("cdr", VPrimitive (function
    | [VList (_ :: t)] -> VList t
    | _ -> raise (EvalError "cdr expects a non-empty list")));
  ("list", VPrimitive (function l -> VList l));
  ("null?", VPrimitive (function
    | [VList []] -> VBool true
    | [VList _] -> VBool false
    | _ -> raise (EvalError "null? expects a list")));
]

let rec to_value = function
  | Number n -> VNumber n
  | Symbol s -> VSymbol s
  | String s -> VString s
  | Bool b -> VBool b
  | List l -> VList (List.map to_value l)

let rec eval env = function
  | Number n -> VNumber n
  | Symbol s -> (try List.assoc s !env with Not_found -> raise (EvalError ("Unknown symbol: " ^ s)))
  | String s -> VString s
  | Bool b -> VBool b
  | List [] -> VList []
  | List (Symbol "quote" :: [e]) -> to_value e
  | List (Symbol "if" :: [cond; thn; els]) ->
      (match eval env cond with
       | VBool false -> eval env els
       | _ -> eval env thn)
  | List (Symbol "define" :: [Symbol var; e]) ->
      let v = eval env e in
      env := (var, v) :: !env;
      v
  | List (Symbol "let" :: [List bindings; body]) ->
      let new_bindings = List.map (function
        | List [Symbol var; e] -> (var, eval env e)
        | _ -> raise (EvalError "Invalid let binding")) bindings
      in
      let new_env = ref (new_bindings @ !env) in
      eval new_env body
  | List (Symbol "lambda" :: [List params; body]) ->
      let param_names = List.map (function Symbol s -> s | _ -> raise (EvalError "Lambda params must be symbols")) params in
      VClosure (param_names, body, !env)
  | List (f :: args) ->
      let f_val = eval env f in
      let arg_vals = List.map (eval env) args in
      apply env f_val arg_vals

and apply env f args =
  match f with
  | VPrimitive p -> p args
  | VClosure (params, body, closure_env) ->
      if List.length params <> List.length args then
        raise (EvalError "Wrong number of arguments")
      else
        let new_env = ref (List.combine params args @ closure_env) in
        eval new_env body
  | _ -> raise (EvalError ("Not a function: " ^ string_of_value f))
