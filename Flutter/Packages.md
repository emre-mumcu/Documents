# Some Useful Packages

```bash
flutter pub add intl                          # Date/number formatting, localization
flutter pub add google_fonts                  # Google Fonts
flutter pub add flutter_svg                   # SVG rendering
flutter pub add form_field_validator          # Form validators
flutter pub add cached_network_image          # Image caching
flutter pub add flutter_rating_bar            # Rating bar widget
flutter pub add flutter_widget_from_html_core # Render HTML as widgets
flutter pub add animations                    # Material motion animations
flutter pub add url_launcher                  # Open URLs, mail, phone
flutter pub add uuid                          # UUID generation
```

Package management commands:

```bash
flutter pub add <package>            # add a dependency
flutter pub add dev:<package>        # add a dev dependency
flutter pub remove <package>
flutter pub get
flutter pub outdated                 # list newer versions
flutter pub upgrade                  # upgrade within constraints
flutter pub upgrade --major-versions # also update constraints in pubspec.yaml
dart pub deps --style=compact        # dependency tree
```

Search packages on [pub.dev](https://pub.dev).
