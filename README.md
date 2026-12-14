# social_app

A Flutter social app on Firebase. Users register and log in, post text and photos, like and comment, add friends, chat one to one, and get a push notification when a friend posts. Light and dark themes.

## Features

- Email registration and login (Firebase Auth), with profile and cover photos and an editable profile
- Feed of posts with images, likes and comments
- Search in posts, friend requests, friends list and user list
- One to one chat with image messages
- Notification list, and push notifications for new posts
- State management with Cubit (flutter_bloc)

## Screenshots

Taken from the web build (`flutter build web --release`), served locally and
opened in headless Chrome at 390x844, signed in with a test account on the
project's own Firebase backend.

| | | |
|---|---|---|
| <img src="docs/screenshots/login.png" width="200"> | <img src="docs/screenshots/register.png" width="200"> | <img src="docs/screenshots/home.png" width="200"> |
| Login | Register | Home feed |
| <img src="docs/screenshots/chats.png" width="200"> | <img src="docs/screenshots/users.png" width="200"> | |
| Chats | Users | |

The feed, the chat list and the user list are empty in these shots because a
single fresh account has nothing in them yet. The "please verify your Email"
bar is the app's real state for an unverified account.

## Stack

Flutter, flutter_bloc, Firebase Auth, Cloud Firestore, Firebase Storage, Firebase Cloud Messaging, and a small Cloud Function for sending push.

## Run it

The app needs a Firebase project. The repo contains `android/app/google-services.json` for the original project. To use your own, replace that file (and add the iOS config) with the ones from your Firebase console.

For the web build, `lib/firebase_options.dart` holds the web app registered in
that same project, so `flutter run -d chrome` works as is. Push notifications
are wired up on mobile only; the web build skips the messaging setup.

```
flutter pub get
flutter run \
  --dart-define=PUSH_FUNCTION_URL=https://<region>-<project>.cloudfunctions.net/sendPush
```

`PUSH_FUNCTION_URL` is optional. Without it the app works and push sending is skipped.

## Push notifications (no keys in the app)

The app holds no FCM server key. When a user publishes a post, the app calls the `sendPush` Cloud Function in `functions/` with the user's Firebase ID token. The function checks the token and sends the message with the Admin SDK (FCM HTTP v1) to the `notification` topic. It only accepts that topic and clips the text it sends.

Deploy it from the project root:

```
cd functions && npm install
firebase deploy --only functions:sendPush
```

Other config goes in with `--dart-define`, never in git.

## Tests and CI

```
flutter analyze
flutter test            # models and the push client
cd functions && npm test   # the Cloud Function logic, with a mocked Admin SDK
```

GitHub Actions runs analyze, the tests and a debug APK build on every push and pull request.

## Known gaps

- Firestore and Storage rules are not part of this repo. Check them in the Firebase console before real use.
- The app id is still `com.example.social_app`.
- No screenshots yet: the app cannot start without a Firebase project, so none were captured here.
- Not verified: a run on a phone or emulator, and a deployed `sendPush` function.

## License

MIT, see [LICENSE](LICENSE).
