# Flutter Widgets

Dart language topics (constructors, mixins, collections, async) are in [Dart](Dart.md).

## App Skeleton

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const StartScreen(),
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(child: Text('Hello')),
    );
  }
}
```

## Stateless Widget

Stateless widgets are used when the UI does not change dynamically after the first build: the content is static and immutable.

In VS Code / Android Studio, type `stless` and press Enter to create one. Manually, extend `StatelessWidget` and override the `build` method, which returns a widget tree:

```dart
class MyStatelessWidget extends StatelessWidget {
  const MyStatelessWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Container(),
    );
  }
}
```

Even if a variable used by the widget changes, the `build` method is not triggered again, so nothing is updated on the UI.

## Stateful Widget

Use a `StatefulWidget` when part of the UI changes dynamically after it is built for the first time.

Extend `StatefulWidget` and override `createState()`, which returns a `State` object. The `State` subclass overrides `build`. Type `stful` and press Enter to create one:

```dart
class MyStatefulWidget extends StatefulWidget {
  const MyStatefulWidget({super.key});

  @override
  State<MyStatefulWidget> createState() => _MyStatefulWidgetState();
}

// Private class: name starts with _
class _MyStatefulWidgetState extends State<MyStatefulWidget> {
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    // Runs once, before the first build.
    // Use addPostFrameCallback to run code after the first frame is rendered:
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ...
    });
  }

  void _increment() {
    setState(() {
      _counter++; // Flutter re-executes build()
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: _increment,
      child: Text('Clicked $_counter times'),
    );
  }
}
```

Calling `setState()` notifies Flutter that the state changed and triggers the `build` method again.

### Stateful Widget Lifecycle

Every Flutter widget has a built-in lifecycle: methods that Flutter executes automatically at certain points in time. The three most important ones:

1. `initState()`: executed when the `State` object is initialized (once).
2. `build()`: executed when the widget is built for the first time AND after `setState()` is called.
3. `dispose()`: executed right before the widget is removed (e.g., because it was displayed conditionally). Dispose controllers here.

## BuildContext

`BuildContext` describes the location of a widget in the widget tree and keeps metadata related to it. It is used to look up inherited data such as `Theme.of(context)`, `MediaQuery.of(context)` and `Navigator.of(context)`.

## Layout Widgets

### Container

`Container` supports decoration, padding, margin and constraints.

```dart
Container(
  margin: const EdgeInsets.all(16),
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      colors: [
        Color.fromARGB(255, 78, 13, 151),
        Color.fromARGB(255, 107, 15, 168),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ),
  child: const MyWidget(),
),
```

### Center

Occupies as much space as it can and centers its child. Inside it, a `Column`/`Row` needs `mainAxisSize: MainAxisSize.min` to take only the space it needs and be centered.

### Column / Row

Accept multiple children.

```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center,      // along the main axis (vertical)
  crossAxisAlignment: CrossAxisAlignment.stretch,   // along the cross axis (horizontal)
  mainAxisSize: MainAxisSize.min,
  children: const [
    Text('One'),
    Text('Two'),
  ],
),
```

### SizedBox

```dart
const SizedBox(height: 16),                // spacing
SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, child: const Text('Full width'))),
SizedBox(height: 300, child: MyChart()),
```

`SizedBox` clips its constraints: content beyond its size overflows.

### FractionallySizedBox

Sizes its child as a fraction of the available space:

```dart
FractionallySizedBox(
  widthFactor: 0.8,   // 80% of the parent's width
  heightFactor: 0.5,
  child: Container(color: Colors.blue),
),
```

### Expanded and Spacer

`Expanded` makes its child fill the remaining space of its parent flex widget (`Row`, `Column`). Use `flex` to divide space proportionally.

A `Row` inside a `Column` (or `Column` inside a `Row`) that has unconstrained children needs an `Expanded` widget, e.g. `Row -> Expanded -> Column`.

`Spacer` takes all the free space between widgets in a `Row` / `Column`:

```dart
Row(
  children: [
    const Text('Left'),
    const Spacer(),
    const Text('Right'),
  ],
),
```

### SingleChildScrollView

Makes a single child scrollable (e.g., a form that may be covered by the keyboard):

```dart
SizedBox(
  height: double.infinity,
  child: SingleChildScrollView(
    child: Column(children: [/* ... */]),
  ),
),
```

### Widget Size Constraints

| Widget | Height | Width |
|---|---|---|
| `Scaffold` | max. device height | max. device width |
| `Column` | as much as possible (unconstrained → infinity) | as much as needed by children |
| `Row` | as much as needed by children | as much as possible (unconstrained → infinity) |
| `Expanded` | as much as available | as much as available |

## Text

```dart
const Text('Hello', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
Text('Hello', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
```

### Google Fonts

```bash
flutter pub add google_fonts
```

```dart
import 'package:google_fonts/google_fonts.dart';

Text(
  'Hello',
  style: GoogleFonts.lato(
    color: Colors.white,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  ),
),
```

## Images and Assets

Register assets in `pubspec.yaml`:

```yaml
flutter:
  assets:
    # Include all files in a folder (not sub folders)
    - assets/images/

    # Or list files explicitly
    - assets/images/image1.png
    - assets/other_files/file1.json

  fonts:
    - family: CustomFont
      fonts:
        - asset: assets/fonts/custom_font.ttf
```

After changing `pubspec.yaml`, run `flutter pub get` and do a full restart (stop and `flutter run` again).

```dart
Image.asset('assets/images/dice-2.png', width: 200),
Image.network('https://example.com/image.jpg'),
```

Transparent image:

```dart
// Way 1: Opacity widget (performance intensive)
Opacity(
  opacity: 0.5,
  child: Image.asset('assets/images/my.png', width: 300),
),

// Way 2: color with alpha (preferred, better performance)
Image.asset(
  'assets/images/my.png',
  width: 300,
  color: const Color.fromARGB(150, 255, 255, 255),
),
```

### Loading Indicator for Network Images

```dart
Image.network(
  imageUrl,
  loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
    if (loadingProgress == null) return child; // fully loaded
    return Center(
      child: CircularProgressIndicator(
        value: loadingProgress.expectedTotalBytes != null
            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
            : null,
      ),
    );
  },
  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
),
```

For caching use the `cached_network_image` package (see [Packages](Packages.md)).

## Buttons

```dart
TextButton(
  onPressed: () {
    // ...
  },
  child: const Text('Roll Dice'),
),

OutlinedButton(
  onPressed: () {},  // anonymous function
  style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
  child: const Text('Start'),
),

// Button with icon
OutlinedButton.icon(
  onPressed: () {},
  style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
  icon: const Icon(Icons.arrow_right_alt),
  label: const Text('Start Quiz'),
),

IconButton(
  icon: const Icon(Icons.add),
  onPressed: _open,
),
```

A `null` `onPressed` disables the button.

### Custom Button

```dart
class AnswerButton extends StatelessWidget {
  // Positional arguments:
  // const AnswerButton(this.text, this.onTap, {super.key});

  // Named arguments (optional by default, so marked as required):
  const AnswerButton({super.key, required this.text, required this.onTap});

  final String text;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 40),
        backgroundColor: const Color.fromARGB(255, 33, 1, 95),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
      ),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}

// Usage:
// AnswerButton('Answer', () {}),                // positional version
// AnswerButton(text: 'Answer', onTap: () {}),   // named version
```

## Switching Screens (Lifting State Up)

The parent `StatefulWidget` holds the active screen and passes a callback to the child.

### Way 1: Widget Variable

```dart
// quiz.dart
class Quiz extends StatefulWidget {
  const Quiz({super.key});

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  Widget? activeScreen;

  @override
  void initState() {
    // Runs ONCE, before the build method
    activeScreen = StartScreen(switchScreen);
    super.initState();
  }

  void switchScreen() {
    // Flutter re-executes the build method
    setState(() {
      activeScreen = const QuestionsScreen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(body: activeScreen),
    );
  }
}
```

```dart
// start_screen.dart
class StartScreen extends StatelessWidget {
  const StartScreen(this.switchScreenFn, {super.key});

  final void Function() switchScreenFn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: OutlinedButton(
        onPressed: switchScreenFn, // or: () { switchScreenFn(); }
        child: const Text('Start'),
      ),
    );
  }
}
```

```dart
// questions_screen.dart
class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  @override
  Widget build(BuildContext context) {
    return const Text('Questions...');
  }
}
```

### Way 2: Identifier and Ternary Expression

```dart
class _QuizState extends State<Quiz> {
  var activeScreen = 'start-screen';

  void switchScreen() {
    setState(() {
      activeScreen = 'questions-screen';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: activeScreen == 'start-screen'
            ? StartScreen(switchScreen)
            : const QuestionsScreen(),
      ),
    );
  }
}
```

### Navigator

For real multi-screen apps use the `Navigator` (or a routing package such as `go_router`):

```dart
// Go to a new screen
Navigator.of(context).push(
  MaterialPageRoute(builder: (ctx) => const DetailsScreen()),
);

// Go back / close the current route (also closes dialogs and bottom sheets)
Navigator.of(context).pop();

// Replace the current screen
Navigator.of(context).pushReplacement(
  MaterialPageRoute(builder: (ctx) => const HomeScreen()),
);
```

## Lists

### ListView

```dart
// Builds all children at once: not efficient for long lists
ListView(children: const [Text('A'), Text('B')]),

// Builds items only when they become visible: efficient for long lists
ListView.builder(
  itemCount: expenses.length,
  itemBuilder: (ctx, index) => Text(expenses[index].title),
),
```

A `ListView` inside a `Column` must be wrapped in `Expanded` (a `Column` gives its children unbounded height):

```dart
Scaffold(
  body: Column(
    children: [
      const Text('Title'),
      Expanded(child: ExpensesList(expenses: expenses)),
    ],
  ),
),
```

### Card

```dart
Card(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(expense.title),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('\$${expense.amount.toStringAsFixed(2)}'),
            const Spacer(),
            Row(
              children: [
                Icon(categoryIcons[expense.category]),
                const SizedBox(width: 8),
                Text(expense.formattedDate),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
),
```

### Dismissible

Swipe to remove a list item:

```dart
ListView.builder(
  itemCount: expenses.length,
  itemBuilder: (ctx, index) => Dismissible(
    key: ValueKey(expenses[index]),          // must be unique and stable
    background: Container(color: Theme.of(context).colorScheme.error),
    onDismissed: (direction) {
      onRemoveExpense(expenses[index]);
    },
    child: ExpenseItem(expenses[index]),
  ),
),
```

## Formatting with intl

```bash
flutter pub add intl
```

```dart
import 'package:intl/intl.dart';

final formatter = DateFormat.yMd();

const categoryIcons = {
  Category.food: Icons.lunch_dining,
  Category.travel: Icons.flight_takeoff,
};

class Expense {
  Expense({required this.title, required this.date, required this.category});

  final String title;
  final DateTime date;
  final Category category;

  String get formattedDate => formatter.format(date);
}

// Usage
Icon(categoryIcons[expense.category]);
```

## Scaffold and AppBar

```dart
MaterialApp(
  home: Scaffold(
    appBar: AppBar(
      title: const Text('Expense Tracker'),
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: _openAddExpenseOverlay,
        ),
      ],
    ),
    body: const ExpensesList(),
  ),
),
```

## Modal Bottom Sheet

```dart
void _openAddExpenseOverlay() {
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true, // the sheet can take the full height
    builder: (ctx) => const NewExpense(),
  );
}

// Close the overlay (inside the sheet)
Navigator.pop(context);
```

## User Input

### TextField

Way 1: store the value with `onChanged`:

```dart
var _enteredTitle = '';

void _saveTitleInput(String input) {
  _enteredTitle = input;
}

TextField(
  onChanged: _saveTitleInput,
  maxLength: 50,
  keyboardType: TextInputType.text,
  decoration: const InputDecoration(label: Text('Title')),
),
ElevatedButton(
  onPressed: () => print(_enteredTitle),
  child: const Text('Save'),
),
```

Way 2: `TextEditingController` (preferred):

```dart
final _titleController = TextEditingController();
final _amountController = TextEditingController();

// Only State classes can override dispose
@override
void dispose() {
  _titleController.dispose();
  _amountController.dispose();
  super.dispose();
}

TextField(
  controller: _amountController,
  keyboardType: TextInputType.number,
  decoration: const InputDecoration(
    prefixText: '\$ ',
    label: Text('Amount'),
  ),
),

// Read the value:
// _titleController.text
// double.tryParse(_amountController.text)
```

### Date Picker

```dart
DateTime? _selectedDate;

// Row in a Row (or Column in a Column) requires Expanded for a proper layout
Expanded(
  child: Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(_selectedDate == null ? 'No date selected' : formatter.format(_selectedDate!)),
      IconButton(
        icon: const Icon(Icons.calendar_month),
        onPressed: _presentDatePicker,
      ),
    ],
  ),
),

// Way 1: then()
void _presentDatePicker() {
  final now = DateTime.now();
  final firstDate = DateTime(now.year - 1, now.month, now.day);
  showDatePicker(context: context, initialDate: now, firstDate: firstDate, lastDate: now)
      .then((value) => setState(() => _selectedDate = value));
}

// Way 2: async / await
Future<void> _presentDatePicker() async {
  final now = DateTime.now();
  final firstDate = DateTime(now.year - 1, now.month, now.day);
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: firstDate,
    lastDate: now,
  );
  setState(() {
    _selectedDate = pickedDate;
  });
}
```

### DropdownButton

```dart
Category _selectedCategory = Category.leisure;

DropdownButton<Category>(
  value: _selectedCategory,
  items: Category.values
      .map((category) => DropdownMenuItem(
            value: category,
            child: Text(category.name.toUpperCase()),
          ))
      .toList(),
  onChanged: (value) {
    if (value == null) return;
    setState(() {
      _selectedCategory = value;
    });
  },
),
```

## Dialogs and SnackBars

### showDialog

```dart
showDialog(
  context: context,
  builder: (ctx) => AlertDialog(
    title: const Text('Invalid input'),
    content: const Text('Please make sure a valid title, amount, date and category was entered.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(ctx),
        child: const Text('OK'),
      ),
    ],
  ),
);
```

### showCupertinoDialog (iOS style)

```dart
import 'package:flutter/cupertino.dart';

showCupertinoDialog(
  context: context,
  builder: (ctx) => CupertinoAlertDialog(
    title: const Text('Invalid input'),
    content: const Text('Please check your input.'),
    actions: [
      CupertinoDialogAction(
        onPressed: () => Navigator.pop(ctx),
        child: const Text('OK'),
      ),
    ],
  ),
);

// Or adaptive: AlertDialog.adaptive(...)
```

### SnackBar (ScaffoldMessenger)

```dart
ScaffoldMessenger.of(context).clearSnackBars();
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    duration: const Duration(seconds: 3),
    content: const Text('Expense deleted.'),
    action: SnackBarAction(
      label: 'Undo',
      onPressed: () {
        // restore the item
      },
    ),
  ),
);
```

## Theming

```dart
MaterialApp(
  // ThemeData() creates a theme from scratch (Material 3 is the default since Flutter 3.16)
  theme: ThemeData(colorScheme: kColorScheme),

  // copyWith overrides only the provided values of an existing theme
  // theme: ThemeData().copyWith(colorScheme: kColorScheme),
  home: const Expenses(),
),
```

### ColorScheme and Text Styles

With `ColorScheme.fromSeed` you specify one color and Flutter creates the matching shades and variations.

```dart
final kColorScheme = ColorScheme.fromSeed(
  seedColor: const Color.fromARGB(255, 96, 59, 181),
);

final kDarkColorScheme = ColorScheme.fromSeed(
  brightness: Brightness.dark,
  seedColor: const Color.fromARGB(255, 5, 99, 125),
);

void main() {
  runApp(
    MaterialApp(
      themeMode: ThemeMode.system, // default
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: kDarkColorScheme,
        cardTheme: const CardThemeData().copyWith(
          color: kDarkColorScheme.secondaryContainer,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      theme: ThemeData().copyWith(
        colorScheme: kColorScheme,
        appBarTheme: const AppBarTheme().copyWith(
          backgroundColor: kColorScheme.onPrimaryContainer,
          foregroundColor: kColorScheme.primaryContainer,
        ),
        cardTheme: const CardThemeData().copyWith(
          color: kColorScheme.secondaryContainer,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kColorScheme.primaryContainer,
          ),
        ),
        textTheme: ThemeData().textTheme.copyWith(
              titleLarge: TextStyle(
                fontWeight: FontWeight.bold,
                color: kColorScheme.onSecondaryContainer,
                fontSize: 16,
              ),
            ),
      ),
      home: const Expenses(),
    ),
  );
}
```

> Recent Flutter versions use `CardThemeData`, `DialogThemeData` and `TabBarThemeData` in `ThemeData` (instead of `CardTheme` etc.).

### Using ThemeData in Widgets

```dart
// Custom style
Text('Title', style: const TextStyle(fontSize: 20)),

// Theme style
Text('Title', style: Theme.of(context).textTheme.titleLarge),
Text('Title', style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.red)),

Container(
  color: Theme.of(context).colorScheme.error.withValues(alpha: 0.75),
  margin: const EdgeInsets.symmetric(horizontal: 16),
),
```

> `Color.withOpacity()` is deprecated; use `withValues(alpha: ...)`.

### Dark Mode

Provide a `darkTheme` (see above). `themeMode: ThemeMode.system` follows the device setting; use `ThemeMode.light` / `ThemeMode.dark` to force one. Check the current brightness:

```dart
final isDarkMode = Theme.of(context).brightness == Brightness.dark;
final isDeviceDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
```

## Responsive and Adaptive Apps

### MediaQuery

```dart
final width = MediaQuery.sizeOf(context).width;
final height = MediaQuery.sizeOf(context).height;

// Space taken by overlays such as the soft keyboard
final keyboardSpace = MediaQuery.viewInsetsOf(context).bottom;
```

> `MediaQuery.sizeOf(context)` is preferred over `MediaQuery.of(context).size` because it only rebuilds when the size changes.

### Lock Device Orientation

```dart
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, // allow only the listed orientations
  ]).then((_) {
    runApp(const MyApp());
  });
}
```

### LayoutBuilder

Builds different layouts depending on the constraints given by the parent:

```dart
return LayoutBuilder(
  builder: (ctx, constraints) {
    final width = constraints.maxWidth;
    return SingleChildScrollView(
      child: Column(
        children: [
          if (width >= 600)
            Row(children: const [/* wide layout */])
          else
            Column(children: const [/* narrow layout */]),
        ],
      ),
    );
  },
);
```

## Debugging

- VS Code: open the panel with **View > Appearance > Panel** and select **Debug Console**.
- Start the app in debug mode (**F5**) and add breakpoints.
- Flutter DevTools: open the command palette, run **Flutter: Open DevTools** and select **Open DevTools in Web Browser**.
- Use `debugPrint()` instead of `print()` for long output.
