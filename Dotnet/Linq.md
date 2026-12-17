# LINQ

LINQ (Language-Integrated Query) is a uniform query syntax in C# to retrieve data from different sources (collections, databases, XML, etc.).

## Why LINQ?

Before C# 2.0, we had to use a `foreach` or a `for` loop to traverse a collection to find particular objects:

```csharp
class Student
{
    public int StudentID { get; set; }
    public string StudentName { get; set; }
    public int Age { get; set; }
}

Student[] studentArray =
{
    new() { StudentID = 1, StudentName = "John",  Age = 18 },
    new() { StudentID = 2, StudentName = "Steve", Age = 21 },
    new() { StudentID = 3, StudentName = "Bill",  Age = 25 },
    new() { StudentID = 4, StudentName = "Ram",   Age = 20 },
    new() { StudentID = 5, StudentName = "Ron",   Age = 31 },
    new() { StudentID = 6, StudentName = "Chris", Age = 17 },
    new() { StudentID = 7, StudentName = "Rob",   Age = 19 },
};

Student[] students = new Student[10];
int i = 0;

foreach (Student std in studentArray)
{
    if (std.Age > 12 && std.Age < 20)
    {
        students[i] = std;
        i++;
    }
}
```

Using a loop is cumbersome, not maintainable and not readable. C# 2.0 introduced delegates (see [Delegates.md](Delegates.md)), which can be used to handle this kind of scenario:

```csharp
delegate bool FindStudent(Student std);

class StudentExtension
{
    public static Student[] Where(Student[] stdArray, FindStudent del)
    {
        int i = 0;
        Student[] result = new Student[10];
        foreach (Student std in stdArray)
        {
            if (del(std))
            {
                result[i] = std;
                i++;
            }
        }
        return result;
    }
}

Student[] teenagers = StudentExtension.Where(studentArray, delegate (Student std)
{
    return std.Age > 12 && std.Age < 20;
});

// The same method works with any criteria
Student[] student5 = StudentExtension.Where(studentArray, delegate (Student std)
{
    return std.StudentID == 5;
});
```

C# 3.0 introduced extension methods, lambda expressions, expression trees, anonymous types and query expressions. These are the building blocks of LINQ, which queries different types of collections and returns the result in a single statement:

```csharp
var teenagers = studentArray.Where(s => s.Age > 12 && s.Age < 20).ToArray();
```

LINQ queries can be written for classes that implement `IEnumerable<T>` or `IQueryable<T>`. The static classes `Enumerable` and `Queryable` contain the LINQ extension methods.

## Query Syntax and Method Syntax

There are two ways to write a LINQ query:

1. **Query syntax** (query expression syntax)
2. **Method syntax** (method extension syntax, fluent syntax)

### Query Syntax

Query syntax is similar to SQL. It starts with the `from` keyword and ends with a `select` or `group` clause.

```csharp
// from <range variable> in <IEnumerable<T> or IQueryable<T> collection>
// <standard query operators> <lambda expression>
// <select or groupBy operator> <result formation>

var result = from s in stringList
             where s.Contains("Tutorials")
             select s;
```

### Method Syntax

Method syntax uses the extension methods of the `Enumerable` or `Queryable` static class. The compiler converts query syntax into method syntax at compile time.

```csharp
var result = stringList.Where(s => s.Contains("Tutorials"));
```

The `Where` extension method accepts a predicate delegate `Func<TSource, bool>`, so you can pass any function that accepts an element and returns a Boolean value.

## Lambda Expressions

C# 3.0 (.NET 3.5) introduced the lambda expression along with LINQ. A lambda expression is a shorter way of representing an anonymous method.

```csharp
// Anonymous method:
delegate (Student s) { return s.Age > 12 && s.Age < 20; };

// The same anonymous method as a lambda expression:
s => s.Age > 12 && s.Age < 20

// Wrap the parameters in parentheses if there is more than one parameter
(s, youngAge) => s.Age >= youngAge;

// Parameter types can be specified explicitly
(Student s, int youngAge) => s.Age >= youngAge;

// Lambda expression without parameters
() => Console.WriteLine("Parameterless lambda expression")

// Multiple statements in the lambda body
(s, youngAge) =>
{
    Console.WriteLine("Lambda expression with multiple statements in the body");
    return s.Age >= youngAge;
}

// Local variable in the lambda body
s =>
{
    int youngAge = 18;
    Console.WriteLine("Lambda expression with multiple statements in the body");
    return s.Age >= youngAge;
}
```

### Assigning a Lambda Expression to a Delegate

A lambda expression can be assigned to a `Func<in T, out TResult>` delegate. The last type parameter of `Func` is the return type; the rest are input parameters. An `Action` delegate has only input parameters.

```csharp
Func<Student, bool> isStudentTeenAger = s => s.Age > 12 && s.Age < 20;
Student std = new() { Age = 21 };
bool isTeen = isStudentTeenAger(std); // returns false

Action<Student> printStudentDetail = s => Console.WriteLine("Name: {0}, Age: {1}", s.StudentName, s.Age);
printStudentDetail(new Student { StudentName = "Bill", Age = 21 }); // Name: Bill, Age: 21
```

## Standard Query Operators

| Classification | Standard Query Operators |
| --- | --- |
| Filtering | `Where`, `OfType` |
| Sorting | `OrderBy`, `OrderByDescending`, `ThenBy`, `ThenByDescending`, `Reverse`, `Order`, `OrderDescending` (.NET 7+) |
| Grouping | `GroupBy`, `ToLookup`, `Chunk` (.NET 6+), `CountBy`, `AggregateBy` (.NET 9+) |
| Join | `Join`, `GroupJoin`, `LeftJoin`, `RightJoin` (.NET 10+), `Zip` |
| Projection | `Select`, `SelectMany`, `Index` (.NET 9+) |
| Aggregation | `Aggregate`, `Average`, `Count`, `LongCount`, `Max`, `Min`, `MaxBy`, `MinBy` (.NET 6+), `Sum` |
| Quantifiers | `All`, `Any`, `Contains` |
| Elements | `ElementAt`, `ElementAtOrDefault`, `First`, `FirstOrDefault`, `Last`, `LastOrDefault`, `Single`, `SingleOrDefault` |
| Set | `Distinct`, `DistinctBy`, `Except`, `ExceptBy`, `Intersect`, `IntersectBy`, `Union`, `UnionBy` (`...By` .NET 6+) |
| Partitioning | `Skip`, `SkipWhile`, `SkipLast`, `Take`, `TakeWhile`, `TakeLast` |
| Concatenation | `Concat`, `Append`, `Prepend` |
| Equality | `SequenceEqual` |
| Generation | `DefaultIfEmpty`, `Empty`, `Range`, `Repeat` |
| Conversion | `AsEnumerable`, `AsQueryable`, `Cast`, `ToArray`, `ToDictionary`, `ToHashSet`, `ToList`, `ToLookup` |

### Where

Returns values from the collection based on a predicate function.

```csharp
var filteredResult = studentList.Where(s => s.Age > 12 && s.Age < 20);

// Query syntax
var filteredResult2 = from s in studentList
                      where s.Age > 12 && s.Age < 20
                      select s;
```

You can call `Where()` more than once in a single query. Chained `Where` calls are combined into a single pass over the collection, but each one adds a delegate call per element. If you split them, place the more restrictive clause first so that the following clauses only run on the elements that pass the previous ones.

### OfType

Returns only the elements of the collection that can be cast to the specified type.

```csharp
ArrayList mixedList = new() { 0, "One", "Two", 3, new Student { StudentID = 1, StudentName = "Bill" } };

var stringResult = mixedList.OfType<string>();   // "One", "Two"
var intResult = mixedList.OfType<int>();         // 0, 3
```

### OrderBy / ThenBy

```csharp
var sorted = studentList
    .OrderBy(s => s.StudentName)
    .ThenByDescending(s => s.Age);
```

### GroupBy

```csharp
var groupedByAge = studentList.GroupBy(s => s.Age);

foreach (var group in groupedByAge)
{
    Console.WriteLine($"Age: {group.Key}, Count: {group.Count()}");
}
```

### Select / SelectMany

```csharp
// Project to an anonymous type
var names = studentList.Select(s => new { s.StudentID, Name = s.StudentName });

// Flatten nested collections
var allCourses = studentList.SelectMany(s => s.Courses);
```

### Deferred Execution

Most LINQ operators are executed lazily: the query runs when it is enumerated (`foreach`, `ToList()`, `Count()`, `First()`, ...), not when it is defined. Call `ToList()`/`ToArray()` to execute the query once and cache the result.

## References

* https://www.tutorialsteacher.com/linq/linq-api
* https://learn.microsoft.com/en-us/dotnet/csharp/linq/
* https://learn.microsoft.com/en-us/dotnet/csharp/linq/standard-query-operators/
