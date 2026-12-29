# Digital Khata

A baki khata for local grocery shops, in Bangla and English. Flutter app for Android 8 and newer.

- Every entry is saved on the phone first (SQLite), so the app works with no internet.
- When there is internet, changes are copied to Firestore. This fits the free Spark plan.
- Pictures are built into the app. Nothing is uploaded.

## Run it

```bash
flutter run
```

Without Firebase the app works fully on one phone, and Settings says the khata is only on this phone.

## Turn on the online copy

1. Create a project at https://console.firebase.google.com (Spark plan).
2. Authentication → Sign-in method: turn on **Anonymous** and **Google**.
3. Firestore Database: create it in production mode. Pick a nearby region such as `asia-south1`; it cannot be changed later.
4. Connect the app. Choose Android, with the application id `com.digitalkhata.app`:

   ```bash
   firebase login
   ```

   ```bash
   flutterfire configure --platforms=android
   ```

   This replaces `lib/firebase_options.dart`.
5. In Project settings → Your apps, add the SHA-1 of your signing key, then run `flutterfire configure` again.
   Google sign-in fails without it. For the debug key:

   ```bash
   keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android
   ```

   Add Play's own signing SHA-1 as well once the app is on Google Play.
6. Publish the security rules and index settings. **Do this before giving the app to anyone.**

   ```bash
   firebase deploy --only firestore
   ```

## Before Google Play

- `android/app/build.gradle.kts` still signs releases with the debug key. Create your own key and keep it safe.
- The application id can never change after the first release.
- Add the OFL licence texts for the four fonts in `assets/fonts`.
- Write a privacy policy: the app stores customers' names, phone numbers and dues.

## Where things are

The app follows MVVM. State is managed with BLoC (`flutter_bloc`).

| Folder | Layer | What is in it |
| --- | --- | --- |
| `lib/data/models/` | Model | The khata's rules. Money is whole poisha, quantity is thousandths. |
| `lib/data/services/` | Model | The phone and the outside world: SQLite, Firestore, the PIN vault, voice, messages. |
| `lib/data/repositories/` | Model | What view models read and write. Every write goes through `journal.dart`, which also keeps Undo. |
| `lib/features/<name>/view_model/` | ViewModel | A Bloc for each screen that shows saved things, a Cubit for the forms that need an answer at once. |
| `lib/features/<name>/view/` | View | The screens of one feature. They read state and send events. |
| `lib/core/` | Shared | Theme, widgets, the page turning, wording and pictures. `core/view_model/` holds the shop settings bloc. |
| `lib/app/` | Wiring | `dependencies.dart` builds the repositories, `app.dart` puts them above the screens. |

A screen sends an event to its bloc, the bloc calls a repository, the repository writes through the journal,
and every bloc that listens reads again.

## Tests

```bash
flutter test
```

To also save a picture of every screen, name an existing folder: `LOOK=/some/folder flutter test`.
