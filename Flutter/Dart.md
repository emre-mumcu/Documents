# Dart Language Notes

Flutter-specific topics (widgets, theming, assets, layout) are in [Widgets](Widgets.md).

## Constructor Parameters

In Dart, constructor (and function) parameters are either positional or named.

### 1. Positional Parameters

Positional parameters are provided in the order they are defined. They are required unless made optional using square brackets (`[]`).

```dart
class ClassName {
  ClassName(this.parameter1, this.parameter2, [this.parameter3 = '']);

  final String parameter1;
  final int parameter2;
  final String parameter3;
}
```

### 2. Named Parameters `{}`

Named parameters are passed using parameter names instead of relying on their order, which improves readability. Named parameters are optional by default; mark them with `required` or give them a default value.

```dart
class MyClass {
  // Constructor with required named parameters
  MyClass({required this.name, required this.age});

  final String name;
  final int age;
}

class MyOtherClass {
  // Constructor with optional named parameters and default values
  MyOtherClass({this.name = 'Unknown', this.age = 0});

  final String name;
  final int age;
}
```

`required` ensures that the parameter must be provided when creating the object. Omitting a required parameter is a compile-time error.

### 3. Optional Parameters

Optional parameters can either be positional (`[]`) or named (`{}`). They are not required when calling a constructor. A non-nullable optional parameter must have a default value; otherwise make its type nullable.

```dart
// Optional positional parameters
class A {
  A([this.parameter1, this.parameter2]);
  final String? parameter1;
  final String? parameter2;
}

// Optional named parameters
class B {
  B({this.parameter1, this.parameter2});
  final String? parameter1;
  final String? parameter2;
}
```

### 4. Default Values

Default values can be assigned to both optional positional and optional named parameters. If no argument is passed, the default value is used.

```dart
// Default values in optional positional parameters
class Person {
  Person([this.name = 'Unknown', this.age = 18]);
  String name;
  int age;
}

// Default values in optional named parameters
class Person2 {
  Person2({this.name = 'Unknown', this.age = 18});
  String name;
  int age;
}

void main() {
  var person = Person(); // Uses default values
  print(person.name);    // Unknown
  print(person.age);     // 18
}
```

### Comparison

|Type|Syntax|Required?|Order Matters?|Default Value Support?|
|:---:|:---:|:---:|:---:|:---:|
|Positional|`(p1, p2)`|Yes|Yes|No|
|Named (required)|`({required p1, required p2})`|Yes|No|No|
|Optional Positional|`([p1, p2])`|No|Yes|Yes|
|Optional Named|`({p1, p2})`|No|No|Yes|

## Named Constructors

Named constructors provide multiple ways to create instances of a class with different initialization logic. Each additional constructor has its own name.

```dart
class Rectangle {
  // Default constructor
  Rectangle(this.width, this.height);

  // Named constructor for a square
  Rectangle.square(double side) : width = side, height = side;

  final double width;
  final double height;

  double area() => width * height;
}

class Person {
  Person(this.name, this.age);

  // Named constructor with an initializer list
  Person.fromMap(Map<String, dynamic> data)
      : name = data['name'] as String,
        age = data['age'] as int;

  final String name;
  final int age;

  void introduce() => print('Hello, my name is $name and I am $age years old.');
}

void main() {
  print(Rectangle(5, 10).area());     // 50.0
  print(Rectangle.square(5).area());  // 25.0

  Person('Alice', 30).introduce();
  Person.fromMap({'name': 'Bob', 'age': 25}).introduce();
}
```

A named constructor in a Flutter widget:

```dart
class GradientContainer extends StatelessWidget {
  const GradientContainer(this.color1, this.color2, {super.key});

  const GradientContainer.purple({super.key})
      : color1 = Colors.deepPurple,
        color2 = Colors.indigo;

  final Color color1;
  final Color color2;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Center(
        child: Text('Hello World', style: TextStyle(color: Colors.white, fontSize: 28)),
      ),
    );
  }
}

// Usage: body: const GradientContainer.purple(),
```

Named constructor using another list (`where` takes a function, so use `=>`):

```dart
class ExpenseBucket {
  const ExpenseBucket({required this.category, required this.expenses});

  ExpenseBucket.forCategory(List<Expense> allExpenses, this.category)
      : expenses = allExpenses.where((e) => e.category == category).toList();

  final Category category;
  final List<Expense> expenses;
}
```

## Initializer Lists

Initializer lists initialize class properties with values that are NOT received as constructor arguments. They run before the constructor body.

```dart
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Expense {
  Expense({required this.title}) : id = uuid.v4();

  final String id;
  final String title;
}
```

## factory Keyword

The `factory` keyword defines a factory constructor. A factory constructor returns an instance of the class but doesn't always create a new one: it can return an existing instance (cache), or an instance of a subclass.

```dart
class Car {
  factory Car(String model) {
    if (model == 'Tesla') {
      return Tesla(); // Returns an instance of a subclass
    }
    return Car._(model); // Returns a normal Car instance
  }

  // Private named constructor
  Car._(this.model);

  final String model;

  void drive() => print('Driving $model');
}

class Tesla extends Car {
  Tesla() : super._('Tesla');

  @override
  void drive() => print('Driving Tesla');
}

void main() {
  Car('Tesla').drive(); // Driving Tesla
  Car('BMW').drive();   // Driving BMW
}
```

Factory constructors are also commonly used for JSON deserialization:

```dart
factory User.fromJson(Map<String, dynamic> json) =>
    User(id: json['id'] as int, name: json['name'] as String);
```

## Singleton Pattern

A singleton is a design pattern where only one instance of a class is created and reused throughout the application.

```dart
class Singleton {
  // Private constructor
  Singleton._internal();

  // Private static field that stores the single instance
  static final Singleton _instance = Singleton._internal();

  // Factory constructor returning the single instance
  factory Singleton() => _instance;

  void doSomething() => print('Doing something');
}

void main() {
  var s1 = Singleton();
  var s2 = Singleton();
  print(identical(s1, s2)); // true
}
```

## with Keyword (Mixins)

The `with` keyword applies mixins to a class. A mixin adds functionality to a class without inheritance. Dart allows a class to extend only one superclass but to apply multiple mixins.

```dart
mixin Logger {
  void log(String message) => print('[LOG] $message');
}

mixin Validator {
  bool isValid(String value) => value.isNotEmpty;
}

class UserService with Logger, Validator {
  void save(String name) {
    if (isValid(name)) log('Saved $name');
  }
}
```

In Flutter, `SingleTickerProviderStateMixin` (for animations) and `Diagnosticable` are common mixins:

```dart
class _MyState extends State<MyWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 1));
}
```

## import

The `import` statement brings libraries, packages, or files into the current file.

```dart
// Core library
import 'dart:math';

// Package added to the project (pubspec.yaml)
import 'package:some_package/some_file.dart';

// Import only specific elements with show
import 'dart:math' show Random;
import 'dart:ui' show Color, lerpDouble;

// Import everything except some elements with hide
import 'dart:math' hide Random;

// Project file with a relative path
import 'utils/helper.dart';

// Use a prefix (as) to avoid name conflicts
import 'package:math_tools/math_tools.dart' as math;
import 'package:geometry_tools/geometry_tools.dart' as geom;
```

File names should be lowercase with words separated by underscores (`styled_text.dart`).

## Super Parameters (`{super.key}`)

```dart
// Long form: pass the key to the parent class (StatelessWidget or StatefulWidget)
HomeScreen({Key? key}) : super(key: key);

// Short form (Dart 2.17+)
const HomeScreen({super.key});
```

`super.parameterName` works for any parameter that is passed unchanged to the parent constructor. `super.key` refers to the `key` parameter of the parent class. The `Key` is used by Flutter's widget tree to identify widgets and optimize updates. Always pass the key with `super.key` in custom widgets, and use `const` constructors for immutable widgets that don't depend on runtime data (performance).

Positional vs. named arguments in a widget constructor:

```dart
class StyledText extends StatelessWidget {
  // Positional argument (mandatory):
  // const StyledText(this.text, {super.key});

  // Named argument (optional by default, so it is marked as required):
  const StyledText({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text);
}
```

## Private Members (`_`)

A leading `_` makes a class, property, method or top-level element private to its library (file).

```dart
class _HelperWidget extends StatelessWidget { /* ... */ }
String _secret = '';
void _open() {}
```

## Getters

```dart
class Quiz {
  final List<String> answers = [];

  List<Map<String, Object>> get summaryData {
    final List<Map<String, Object>> summary = [];
    // ...
    return summary;
  }

  int get answerCount => answers.length;
}
```

## Functions

```dart
// Named function
int add(int a, int b) {
  return a + b;
}

// Arrow function (single expression)
int multiply(int a, int b) => a * b;

// Anonymous function
final greet = (String name) {
  print('Hello $name');
};

// Anonymous arrow function
final isEven = (int n) => n % 2 == 0;

// Function as a type (e.g., a callback)
final void Function() onTap;
final void Function(String value) onChanged;
```

## Enums

```dart
enum Category { food, travel, leisure, work }

class Expense {
  Expense({required this.category});
  final Category category;
}

// Enhanced enums (Dart 2.17+)
enum Planet {
  mercury(diameter: 4879),
  earth(diameter: 12742);

  const Planet({required this.diameter});
  final int diameter;
}

print(Category.food.name); // food
```

## Loops

```dart
for (final expense in expenses) {
  print(expense.title);
}

for (var i = 0; i < 3; i++) {
  print(i);
}

expenses.forEach((e) => print(e.title));
```

## Collections: if, for and Spread

### Using `if` in Lists

```dart
final myList = [
  1,
  2,
  if (condition) 3,
];

// With an else case
final myList2 = [
  1,
  2,
  if (condition) 3 else 4,
];

// Or a ternary expression
final myList3 = [
  1,
  2,
  condition ? 3 : 4,
];
```

### Using `for` in Lists

```dart
final numbers = [5, 6];

final myList = [
  1,
  2,
  for (final num in numbers) num,
];
```

### Spread Operator (`...`)

```dart
const numbers = [1, 2, 3];

const nested = [numbers, 4];    // [[1, 2, 3], 4]
const merged = [...numbers, 4]; // [1, 2, 3, 4]

List<int>? maybeNull;
final safe = [...?maybeNull, 4]; // null-aware spread
```

`for ... in` inside a list is an alternative to `map()` + spread when values must be transformed:

```dart
final numbers = [5, 6];

final a = [1, 2, ...numbers.map((n) => n * 2)]; // [1, 2, 10, 12]
final b = [1, 2, for (final n in numbers) n * 2]; // [1, 2, 10, 12]
```

## Null Safety

```dart
String? name;             // nullable
String name2 = 'x';       // non-nullable
late String name3;        // initialized later, before first use

print(name?.length);      // null-aware access
print(name ?? 'default'); // if-null
name ??= 'set if null';
print(name!.length);      // assert non-null (throws if null)
```

## Future and async / await

A `Future` represents a value (or error) that will be available later, for example the result of an HTTP request or a file read.

```dart
Future<String> fetchUser() async {
  await Future.delayed(const Duration(seconds: 1));
  return 'Alice';
}

// async / await
Future<void> main() async {
  try {
    final user = await fetchUser();
    print(user);
  } catch (e) {
    print('Error: $e');
  }
}

// then / catchError
fetchUser().then((user) => print(user)).catchError((e) => print(e));

// Run several futures in parallel
final results = await Future.wait([fetchUser(), fetchUser()]);
```

A `Stream` delivers a sequence of asynchronous values (`await for (final value in stream) { ... }`). In Flutter, use `FutureBuilder` / `StreamBuilder` to build UI from them.

## Platform Check

```dart
import 'dart:io' show Platform;            // not available on web
import 'package:flutter/foundation.dart';  // kIsWeb

final isIOS = !kIsWeb && Platform.isIOS;
final isAndroid = !kIsWeb && Platform.isAndroid;

// Prefer the theme platform inside widgets (works on web too):
final platform = Theme.of(context).platform; // TargetPlatform.iOS, ...
```
