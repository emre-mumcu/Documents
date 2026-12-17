# Create Your Flutter Package

## Create a New Package

```bash
# Dart-only package (also usable from Flutter apps)
flutter create --template=package my_package_name

# Package with platform-specific code (Android, iOS, ...)
flutter create --template=plugin --platforms=android,ios my_plugin_name
```

## Develop Your Package

Implement your functionality in `lib/my_package_name.dart` or create additional Dart files (put private implementation files under `lib/src/` and export the public API from `lib/my_package_name.dart`).

Add proper comments and API documentation using DartDoc syntax (`///`).

Write tests in the `test/` directory to make sure your package works as expected.

## Prepare for Publishing

1. Update `pubspec.yaml` to provide metadata for your package:

```yaml
name: my_package_name
description: A brief description of your package (60-180 characters recommended).
version: 1.0.0
homepage: https://github.com/<username>/my_package_name
repository: https://github.com/<username>/my_package_name

environment:
  sdk: ^3.10.0
  flutter: ">=3.38.0"

dependencies:
  flutter:
    sdk: flutter

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

2. Create a Flutter app in the `example/` directory to demonstrate how to use your package:

```bash
cd example
flutter create .
# Then modify example/lib/main.dart to import and use your package
```

3. Write documentation:

* `README.md`: detailed usage instructions, examples, and screenshots.
* `CHANGELOG.md`: changes for each version.
* `LICENSE`: a valid open-source license (e.g., MIT License).

4. Analyze and test your package locally:

```bash
flutter analyze
flutter test
dart doc    # generates API documentation into doc/api
```

5. Check for issues with a dry run:

```bash
dart pub publish --dry-run
```

## Publish to pub.dev

Log in to your pub.dev account (a Google account is used):

```bash
dart pub login
dart pub logout
```

Publish your package:

```bash
dart pub publish
```

> Published versions cannot be deleted. Use `dart pub publish --dry-run` and increase `version` in `pubspec.yaml` before every release.

## References

- [Developing packages & plugins](https://docs.flutter.dev/packages-and-plugins/developing-packages)
- [Publishing packages](https://dart.dev/tools/pub/publishing)
