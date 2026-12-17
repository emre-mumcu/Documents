# Functions in JavaScript

Broadly speaking, JavaScript has four kinds of functions:

* **Regular function**: can return anything; always runs to completion after invocation.
* **Generator function**: returns a `Generator` object; can be paused and resumed with the `yield` operator.
* **Async function**: returns a `Promise`; can be paused and resumed with the `await` operator.
* **Async generator function**: returns an `AsyncGenerator` object; both `await` and `yield` can be used.

For every kind of function, there are three ways to define it:

* **Declaration**: `function`, `function*`, `async function`, `async function*`
* **Expression**: `function`, `function*`, `async function`, `async function*`
* **Constructor**: `Function()`, `GeneratorFunction()`, `AsyncFunction()`, `AsyncGeneratorFunction()`

In addition, there are **arrow functions** and **methods**.

Classes are conceptually not functions (they throw an error when called without `new`), but they inherit from `Function.prototype` and `typeof MyClass === "function"`.

```js
// Declaration
function multiply(x, y) {
  return x * y;
} // No need for semicolon here

// Expression: anonymous function assigned to a variable
const multiply2 = function (x, y) {
  return x * y;
};

// Expression: the function has its own name
const multiply3 = function funcName(x, y) {
  return x * y;
};

// Arrow function
const multiply4 = (x, y) => x * y;

// Method
const obj = {
  multiply(x, y) {
    return x * y;
  },
};

// Constructor (avoid: runtime compilation, global scope only)
const multiply5 = new Function("x", "y", "return x * y");
```

## Function Declaration

The traditional way to define a function: the `function` keyword, the function name and the parameters.

Function declarations are **hoisted**: they are processed before any other code, so the function can be called before and after its definition.

```js
add(2, 3); // works: declarations are hoisted

function add(a, b) {
  console.log(a + b);
}
```

## Function Expression

The function is defined as an expression and stored in a variable. The variable name is used to call the function.

Function expressions are **not hoisted**: they are evaluated only when the interpreter reaches that line, so the function can be used only after the definition.

```js
const add = function (a, b) {
  console.log(a + b);
};

add(2, 3);
```

For function expressions, the function name and the variable the function is assigned to are unrelated. The variable can be reassigned; the function name can only be used within the function's body:

```js
const y = function x() {};
console.log(x); // ReferenceError: x is not defined
```

## Notes

* `Function()` constructor, function expressions and function declarations create full-fledged function objects that can be constructed with `new`. Arrow functions and methods cannot be constructed.
* Only function declarations are hoisted. With other syntaxes, the function is visible only after the definition.
* Arrow functions and the `Function()` constructor always create anonymous functions, so they can't easily call themselves recursively. Assign an arrow function to a variable to call it recursively.
* Arrow functions don't have their own `arguments` or `this`.
* The `Function()` constructor cannot access local variables; it only has access to the global scope. It causes runtime compilation and is often slower.

## Arrow Function Expressions

Arrow functions were introduced in ES6 (ES2015). An arrow function expression is a compact alternative to a traditional function expression, with some semantic differences and deliberate limitations:

* Arrow functions don't have their own bindings to `this`, `arguments`, or `super`, and should not be used as methods.
* Arrow functions cannot be used as constructors. Calling them with `new` throws a `TypeError`. They also don't have access to `new.target`.
* Arrow functions cannot use `yield` within their body and cannot be generator functions.

### Syntax

```js
param => expression
(param) => expression
(param1, paramN) => expression

param => {
  statements
}
(param1, paramN) => {
  statements
}
```

Rest parameters, default parameters, and destructuring within params are supported and always require parentheses:

```js
(a, b, ...r) => expression
(a = 400, b = 20, c) => expression
([a, b] = [10, 20]) => expression
({ a, b } = { a: 10, b: 20 }) => expression
```

Arrow functions can be async by prefixing the expression with `async`:

```js
async param => expression
async (param1, param2, ...paramN) => {
  statements
}
```

### From Traditional Function to Arrow Function

Each step is a valid arrow function:

```js
// Traditional anonymous function
(function (a) {
  return a + 100;
});

// 1. Remove the word "function" and place an arrow between the parameter and the opening body brace
(a) => {
  return a + 100;
};

// 2. Remove the body braces and the word "return": the return is implied
(a) => a + 100;

// 3. Remove the parameter parentheses (only possible with exactly one simple parameter)
a => a + 100;
```

Multiple parameters or no parameters require parentheses:

```js
(a, b) => a + b + 100;
() => a + b + 100;
```

### Function Body

Arrow functions can have either a **concise body** (a single expression, which becomes the implicit return value) or a **block body** (requires an explicit `return`):

```js
const square = (x) => x * x;   // concise body, implied "return"

const great = (a, b) => {      // block body, explicit "return" needed
  if (a > b) return "a is greater";
  return "b is greater";
};

console.log(great(3, 5));
```

Arrow functions are always unnamed. If the function needs to call itself, use a named function expression, or assign the arrow function to a variable:

```js
function bob(a) {         // traditional function
  return a + 100;
}

const bob2 = (a) => a + 100;  // arrow function assigned to a variable
```

### Returning Object Literals

Returning an object literal with the concise body syntax `(params) => { object: literal }` does not work as expected: if the token following the arrow is a left brace, the code inside the braces is parsed as a block of statements, where `foo` is a label, not a key of an object literal.

```js
const func = () => { foo: 1 };
// Calling func() returns undefined!

const func2 = () => { foo: function () {} };
// SyntaxError: function statement requires a name

const func3 = () => { foo() {} };
// SyntaxError: Unexpected token '{'
```

Wrap the object literal in parentheses:

```js
const func = () => ({ foo: 1 });
```

## Immediately Invoked Function Expression (IIFE)

What do parentheses surrounding a function mean?

```js
(function () {
  // ...
})();

(() => {
  // ...
})();
```

This is a self-executing anonymous function (IIFE). The first set of parentheses contains the function expression, the second set of parentheses executes it.

The parentheses are required because `function` can be either a statement or an expression depending on context; the parentheses force it to be an expression. Without them you get a syntax error, because the parser sees the `function` keyword and expects a function declaration, which must have a name:

```js
function () {
  alert('hello');
}();
// SyntaxError: Function statements require a function name
```

Where the code is already in expression context, the parentheses are not needed: `var x = function () { return 1; }();` is valid. If you write semicolon-free code, put a `;` before a line that starts with `(`, otherwise it may be parsed as a continuation of the previous line:

```js
;(function () {
  // ...
})()
```

IIFEs were the classic way to create a private scope. In modern code, ES modules and block scope (`let`, `const`, `{ }`) usually replace them.

## References

* <https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Functions>
* <https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Functions/Arrow_functions>
* <https://developer.mozilla.org/en-US/docs/Glossary/IIFE>
