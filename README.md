# Lost & Found Community (Flutter)

Covers **Epics 1-4**: Authentication, Item Management, Listing/Search/Filtering,
and Contact & Item Resolution. Runs on **web, Android and iOS**. No paid services:
data is stored locally (browser localStorage on web, device storage on mobile).

## Run it
```bash
cd lost_and_found
flutter create . --platforms=web,android,ios   # generates platform folders (keeps lib/ and pubspec.yaml)
flutter pub get
flutter run -d chrome      # web
flutter run                # phone / emulator
flutter test               # unit tests
flutter build web          # production web build -> build/web
```
iOS only: add NSPhotoLibraryUsageDescription and NSCameraUsageDescription to
ios/Runner/Info.plist. If you used a previous version, just replace lib/, test/ and
pubspec.yaml, then run `flutter pub get`.

## Epic -> code map
| Subtask | Where |
|---|---|
| 1.1.x Registration | lib/screens/register_screen.dart, validators.dart, AuthService.register |
| 1.2.x Login / Logout | lib/screens/login_screen.dart, AuthService.login/logout (logout icon on home) |
| 2.1.x / 2.2.x Lost + Found reports | lib/screens/report_form_screen.dart |
| 2.3.x Item details | lib/screens/item_detail_screen.dart |
| 3.1.x Listing + cards | lib/screens/home_screen.dart |
| 3.2.x Search + filters | home_screen.dart, filterItems() in models/item_report.dart |
| 4.1.1 Store contact with report | `contact` field in ItemReport + form |
| 4.1.2 Show contact on details | item_detail_screen.dart (Contact card) |
| 4.1.3 Contact option | "Send email" / "Call" / "Copy" buttons (url_launcher, free) |
| 4.2.1 Resolved status | `resolved`, `resolvedAt` in ItemReport |
| 4.2.2-4.2.3 Mark as resolved + save | Storage.markResolved (owner only) |
| 4.2.4 Display updated status | RESOLVED badge, grey card, banner, Status filter, header counter |
| All "Test" subtasks | test/app_test.dart |

## Notes
* Reports are local to the browser/device. To share across users later, replace
  lib/services/storage.dart with a hosted backend; nothing else needs to change.
* Photos are resized (800px, 70% quality) and stored as base64; localStorage is ~5 MB.
* Passwords are stored as SHA-256 hashes.
