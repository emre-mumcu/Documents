# Delegates

A delegate is a type that safely encapsulates a method, similar to a function pointer in C and C++. Unlike C function pointers, delegates are object-oriented, type safe, and secure.

The following example declares a delegate named `Callback` that can encapsulate a method that takes a string as an argument and returns void:

```csharp
public delegate void Callback(string message);

// Create a method for a delegate.
public static void DelegateMethod(string message)
{
    Console.WriteLine(message);
}

// Instantiate the delegate.
Callback handler = DelegateMethod;

// Call the delegate.
handler("Hello World");
```

Invoking a delegate calls the method attached to the delegate instance. The parameters passed to the delegate by the caller are passed to the method. The delegate returns the return value, if any, from the method.

Delegate types are derived from the `Delegate` class in .NET. Delegate types are sealed, they can't be derived from, and it isn't possible to derive custom classes from `Delegate`.

Because the instantiated delegate is an object, it can be passed as an argument, or assigned to a property. A method can accept a delegate as a parameter, and call the delegate at some later time. This is known as an asynchronous callback, and is a common method of notifying a caller when a long process completes.

## Multicast Delegates

A delegate can call more than one method when invoked, referred to as multicasting. To add an extra method to the delegate's list of methods (the invocation list), add two delegates using the addition or addition assignment operators (`+` or `+=`):

```csharp
var obj = new MethodClass();

Callback d1 = obj.Method1;
Callback d2 = obj.Method2;
Callback d3 = DelegateMethod;

// Both types of assignment are valid.
Callback allMethodsDelegate = d1 + d2;
allMethodsDelegate += d3;
```

When `allMethodsDelegate` is invoked, all three methods are called in order. If the delegate uses reference parameters, the reference is passed sequentially to each of the three methods in turn, and any changes by one method are visible to the next method. When any of the methods throws an exception that isn't caught within the method, that exception is passed to the caller of the delegate and no subsequent methods in the invocation list are called. If the delegate has a return value and/or out parameters, it returns the return value and parameters of the last method invoked.

To remove a method from the invocation list, use the subtraction or subtraction assignment operators (`-` or `-=`):

```csharp
// Remove Method1
allMethodsDelegate -= d1;

// Copy allMethodsDelegate while removing d2
Callback oneMethodDelegate = (allMethodsDelegate - d2)!;
```

Because delegate types are derived from `System.Delegate`, the methods and properties defined by that class can be called on the delegate. For example, to find the number of methods in a delegate's invocation list:

```csharp
int invocationCount = allMethodsDelegate.GetInvocationList().Length;
```

Multicast delegates are used extensively in event handling.

## Variance in Delegates

.NET Framework 3.5 introduced variance support for matching method signatures with delegate types in all delegates in C#. This means that you can assign to delegates not only methods that have matching signatures, but also methods that return more derived types (covariance) or that accept parameters that have less derived types (contravariance) than that specified by the delegate type. This includes both generic and non-generic delegates.

```csharp
public class First { }
public class Second : First { }
public delegate First SampleDelegate(Second a);
public delegate R SampleGenericDelegate<A, R>(A a);

// Matching signature.
public static First ASecondRFirst(Second second) => new First();

// The return type is more derived.
public static Second ASecondRSecond(Second second) => new Second();

// The argument type is less derived.
public static First AFirstRFirst(First first) => new First();

// The return type is more derived and the argument type is less derived.
public static Second AFirstRSecond(First first) => new Second();

// Assigning a method with a matching signature to a non-generic delegate.
// No conversion is necessary.
SampleDelegate dNonGeneric = ASecondRFirst;
// Assigning a method with a more derived return type and less derived
// argument type to a non-generic delegate. The implicit conversion is used.
SampleDelegate dNonGenericConversion = AFirstRSecond;

// Assigning a method with a matching signature to a generic delegate.
// No conversion is necessary.
SampleGenericDelegate<Second, First> dGeneric = ASecondRFirst;
// Assigning a method with a more derived return type and less derived
// argument type to a generic delegate. The implicit conversion is used.
SampleGenericDelegate<Second, First> dGenericConversion = AFirstRSecond;
```

## Variance in Generic Type Parameters

In .NET Framework 4 or later you can enable implicit conversion between delegates, so that generic delegates that have different types specified by generic type parameters can be assigned to each other, if the types are inherited from each other as required by variance.

To enable implicit conversion, you must explicitly declare generic parameters in a delegate as covariant or contravariant by using the `out` or `in` keyword.

```csharp
// Type T is declared covariant by using the out keyword.
public delegate T SampleGenericDelegate<out T>();

public static void Test()
{
    SampleGenericDelegate<string> dString = () => " ";

    // You can assign delegates to each other,
    // because the type T is declared covariant.
    SampleGenericDelegate<object> dObject = dString;
}
```

If you use only variance support to match method signatures with delegate types and do not use the `in` and `out` keywords, you may find that sometimes you can instantiate delegates with identical lambda expressions or methods, but you cannot assign one delegate to another.

```csharp
public delegate T SampleGenericDelegate<T>();

public static void Test()
{
    SampleGenericDelegate<string> dString = () => " ";

    // You can assign the dObject delegate to the same lambda expression
    // as dString delegate because of the variance support for matching
    // method signatures with delegate types.
    SampleGenericDelegate<object> dObject = () => " ";

    // The following statement generates a compiler error
    // because the generic type T is not marked as covariant.
    // SampleGenericDelegate<object> dObject = dString;
}
```

## Generic Delegates That Have Variant Type Parameters

.NET Framework 4 introduced variance support for generic type parameters in several existing generic delegates:

* `Action` delegates from the `System` namespace, for example, `Action<T>` and `Action<T1,T2>`
* `Func` delegates from the `System` namespace, for example, `Func<TResult>` and `Func<T,TResult>`
* The `Predicate<T>` delegate
* The `Comparison<T>` delegate
* The `Converter<TInput,TOutput>` delegate

## Built-in Generic Delegates

### Action&lt;T&gt;

Encapsulates a method that has a single parameter and does not return a value. (`Action` has no parameters; `Action<T1,...,T16>` up to 16 parameters.)

Type parameter `T`: The type of the parameter of the method that this delegate encapsulates. This type parameter is contravariant. That is, you can use either the type you specified or any type that is less derived.

```csharp
List<string> names = ["Bruce", "Alfred", "Tim", "Richard"];

// Display the contents of the list using the Print method.
names.ForEach(Print);

// The following demonstrates the anonymous method feature of C#
// to display the contents of the list to the console.
names.ForEach(delegate (string name)
{
    Console.WriteLine(name);
});

void Print(string s)
{
    Console.WriteLine(s);
}
```

### Func&lt;TResult&gt;

Encapsulates a method that has no parameters and returns a value of the type specified by the `TResult` parameter. (`Func<T1,...,T16,TResult>` accepts up to 16 parameters; the last type parameter is always the return type.)

Type parameter `TResult`: The type of the return value of the method that this delegate encapsulates. This type parameter is covariant. That is, you can use either the type you specified or any type that is more derived.

### Predicate&lt;T&gt;

Represents the method that defines a set of criteria and determines whether the specified object meets those criteria.

Type parameter `T`: The type of the object to compare. This type parameter is contravariant.

Return value `bool`: `true` if obj meets the criteria defined within the method represented by this delegate; otherwise, `false`.

### Comparison&lt;T&gt;

Represents the method that compares two objects of the same type.

Type parameter `T`: The type of the objects to compare. This type parameter is contravariant.

### Converter&lt;TInput,TOutput&gt;

Represents a method that converts an object from one type to another type.

Type parameter `TInput`: The type of object that is to be converted. This type parameter is contravariant. `TOutput` is the type the input object is to be converted to.

## Passing Delegates to Methods

### A Method That Takes an Action

`Action` is a delegate that represents a method that returns void.

```csharp
void Execute(Action action)
{
    action(); // invoke the delegate
}

// Passing a lambda
Execute(() => Console.WriteLine("Hello!"));

// Passing a method group
void SayHi() => Console.WriteLine("Hi there!");
Execute(SayHi);
```

### A Method That Takes an Action&lt;T&gt;

If the delegate has parameters, you can pass them via lambda or method group.

```csharp
void ExecuteWithParam(Action<string> action)
{
    action("World");
}

// Lambda inline
ExecuteWithParam(name => Console.WriteLine($"Hello {name}"));

// Method group
void PrintName(string name) => Console.WriteLine($"Hello {name}");
ExecuteWithParam(PrintName);
```

### A Method That Takes a Func

`Func` represents a method that returns a value.

```csharp
void RunCalculation(Func<int, int, int> func)
{
    int result = func(5, 3);
    Console.WriteLine($"Result: {result}");
}

// Lambda
RunCalculation((a, b) => a + b);

// Method group
int Multiply(int x, int y) => x * y;
RunCalculation(Multiply);
```

### A Custom Delegate

```csharp
delegate double MathOp(double a, double b);

void Compute(MathOp op)
{
    double result = op(10, 5);
    Console.WriteLine($"Result: {result}");
}

// Lambda
Compute((x, y) => x / y);

// Method group
double Subtract(double a, double b) => a - b;
Compute(Subtract);
```

## Example: Action&lt;MvcOptions&gt; in ASP.NET Core

In `AddMvc(this IServiceCollection services, Action<MvcOptions> setupAction)` the second parameter is a delegate (`Action<MvcOptions>`): a reference to a method that takes an `MvcOptions` object and configures it. The same pattern is used by `AddControllers`, `AddControllersWithViews` and most `Add...` / `Configure...` methods. See also [MVC-Services.md](MVC-Services.md).

```csharp
// 1. Lambda expression (inline)
builder.Services.AddMvc(options =>
{
    options.Filters.Add(new AutoValidateAntiforgeryTokenAttribute());
    options.MaxModelBindingCollectionSize = 1000;
});

// 2. Named method (the method behaves as an Action<MvcOptions>)
void ConfigureMvc(MvcOptions options)
{
    options.Filters.Add(new RequireHttpsAttribute());
    options.SuppressAsyncSuffixInActionNames = false;
}

builder.Services.AddMvc(ConfigureMvc);

// 3. Explicit delegate instance
Action<MvcOptions> setup = options =>
{
    options.RespectBrowserAcceptHeader = true; // content negotiation
};

builder.Services.AddMvc(setup);

// 4. Anonymous method (delegate keyword, older style but valid)
builder.Services.AddMvc(delegate (MvcOptions options)
{
    options.EnableEndpointRouting = false;
});

// 5. Chaining multiple delegates (Action is multicast)
Action<MvcOptions> configureFilters = o => o.Filters.Add(new AuthorizeFilter());
Action<MvcOptions> configureBinding = o => o.MaxModelBindingCollectionSize = 2000;

builder.Services.AddMvc(configureFilters + configureBinding);
```

## References

* https://learn.microsoft.com/en-us/dotnet/csharp/programming-guide/delegates/using-delegates
* https://learn.microsoft.com/en-us/dotnet/csharp/programming-guide/concepts/covariance-contravariance/variance-in-delegates
