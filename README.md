# retain_refresh

Keep the last successful value visible when the next refresh is slow or fails. A freshness window can skip unnecessary requests.

## Install from GitHub

Add to pubspec.yaml and run **flutter pub get**.

```yaml
dependencies:
  retain_refresh:
    git:
      url: https://github.com/kalai7788/retain_refresh.git
```

## Example

```dart
import 'package:retain_refresh/retain_refresh.dart';

Future<void> loadInbox(Future<int> Function() countUnread) async {
  final inbox = RetainRefresh<int>(countUnread);
  await inbox.refresh();
  await inbox.refresh(maxAge: const Duration(minutes: 2));
  await inbox.refresh(force: true);
  if (inbox.hasValue) print(inbox.value);
  if (inbox.error != null) print('Could not update inbox');
  inbox.dispose();
}
```

## Integration notes

In a screen, keep the controller in State and rebuild with ListenableBuilder. Check refreshing and hasValue separately. A forced refresh supersedes pending results without cancelling transport. Call clear on sign-out. Values live in memory only.

## Development

Flutter 3.19+ and Dart 3.3+. Run `flutter pub get`, `flutter analyze` and `flutter test`.

MIT · [Kalaiyarasu](https://github.com/kalai7788)
