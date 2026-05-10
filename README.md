# 🚀 Lispy: A Programmable Lisp Interpreter

A high-performance, lexically-scoped Lisp interpreter
implemented in OCaml using a formal LR grammar for robust
expression evaluation and functional programming
extensibility.

---

## 🧐 What is this?

Imagine a language where **code and data look exactly the same**. That's Lisp. This interpreter takes "S-expressions" (text inside parentheses) and transforms them into live code.

### Is it just a math solver?
**No.** While you can do `(+ 1 2)`, you can also:
- 📦 **Store data**: `(define x 10)`
- 🛠️ **Build tools**: `(lambda (n) (* n n))`
- ➰ **Run logic**: `(if (= x 10) "Yes" "No")`
- 📚 **Process lists**: `(cons 1 (list 2 3))`

---

## 📝 Syntax at a Glance

Everything in Lispy follows the same simple rule: `(operation argument1 argument2 ...)`

| Feature | Syntax Example | Result |
| :--- | :--- | :--- |
| **Math** | `(+ 10 5)` | `15` |
| **Logic** | `(> 10 5)` | `#t` (True) |
| **Variables** | `(define age 25)` | Stores `25` as `age` |
| **Local Scope** | `(let ((x 5)) (* x x))` | `25` (x only exists here) |
| **Lists** | `(list 1 2 3)` | `(1 2 3)` |
| **Functions** | `(lambda (x) (+ x 1))` | Returns a function |
| **Conditionals** | `(if #t "Yes" "No")` | `"Yes"` |
| **Quotes** | `(quote (1 2))` | Returns the list `(1 2)` literally |

---

## 🛠️ The OCaml Toolchain: Why these packages?

To build a professional language, we don't just write one giant file. We use the OCaml "Power Trio":

1.  **`dune` (The Architect)**:
    - **What it is**: The industry-standard build system for OCaml.
    - **Why we need it**: It manages compilation, handles dependencies, and ensures that building the project is as simple as running `dune build`. It "glues" our lexer, parser, and logic together.
2.  **`menhir` (The Parser Generator)**:
    - **How it works**: You give it a "Grammar" (in `parser.mly`). For example: *"A List must start with a `(` and end with a `)`."* 
    - **The Job**: Menhir reads the tokens from the Lexer and checks if they "snap together" according to your rules. If you write `(+ 1 2`, Menhir sees the missing `)` and says: *"Hey, that's a Syntax Error! The manual says you need a closing parenthesis here."*
    - **Why we need it**: It automatically builds the **Tree** (AST) for us, so we don't have to write thousands of lines of code to handle nested parentheses.
3.  **`ocamllex` (The Lexer)**:
    - **What it is**: A "Lexical Analyzer" generator.
    - **Why we need it**: Before the parser can understand `(+ 1 2)`, the lexer must "see" it as a series of tokens: `LPAREN`, `SYMBOL("+")`, `NUMBER(1)`, `NUMBER(2)`, `RPAREN`. It turns raw text into meaningful chunks.

---

## 🏗️ Technical Deep Dive: Explaining the Code

### 1. The AST (`lib/ast.ml`) - *Modeling Reality*
The Abstract Syntax Tree (AST) is the internal representation of your code.
```ocaml
type expr =
  | Number of float      (* e.g., 3.14 *)
  | Symbol of string     (* e.g., +, x, define *)
  | String of string     (* e.g., "hello" *)
  | List of expr list    (* e.g., (+ 1 2) is a list of 3 items *)
  | Bool of bool         (* e.g., #t, #f *)
```
**Why this matters**: In OCaml, these are **Variants**. They allow the compiler to check that every single possible type of code is handled. If we add a new type (like `Vecto`), the compiler will tell us exactly where we forgot to update the logic.

### 2. The Evaluator (`lib/eval.ml`) - *The Brain*
The `eval` function is where the magic happens. It takes an `expr` and an `env` (environment) and returns a `value`.

- **Recursion**: To solve `(+ 1 (* 2 3))`, the evaluator first solves `(* 2 3)`, gets `6`, then solves `(+ 1 6)`.
- **Lexical Scoping (Closures)**: When you define a function with `lambda`, it "captures" the variables available at that moment. This is why functions in Lisp are so powerful—they carry their context with them.
- **Environment**: A simple list of pairs `(name, value)`. When you say `x`, we just look it up in this list.

### 3. The Parser/Lexer (`lib/parser.mly`, `lib/lexer.mll`)
- **Lexer**: Uses regex to find patterns. `'-'? digit+` becomes a `NUMBER`.
- **Parser**: Defines the structure. `LPAREN; list(expr); RPAREN` tells the computer that anything inside parentheses is a `List` of other expressions.

---

## 🚀 Getting Started

### 1. Install Tools
```bash
opam install dune menhir
```

### 2. Build & Run
```bash
dune build
dune exec lispy
```

### 3. Run Tests
```bash
dune test
```

---

## 🧪 Try This!
Paste this into the REPL to see recursion in action:

```lisp
;; Define a function to calculate Factorial
(define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))

;; Calculate 5! (5 * 4 * 3 * 2 * 1)
(fact 5)
;; Result: 120
```

