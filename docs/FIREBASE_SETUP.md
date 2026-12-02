# Optional Firebase Authentication branch

This work belongs to `feature/firebase-auth`. Keep `main` as the working offline submission. Merge only if the instructor confirms that Firebase is required.

## Current scope

- Email/password registration and login using Firebase Authentication.
- Email verification before opening the menu, including resend and recheck.
- Auth-state routing, remembered sign-in and Firebase sign-out.
- Helpful errors for incorrect credentials, duplicate emails and network failures.
- The cart, menu and orders remain local. Firebase Auth does not save order history.

**A cloud project is not connected yet.** `lib/firebase_options.dart` deliberately reports that setup is required. FlutterFire CLI replaces that file with the real client configuration when a project is selected. There are no invented cloud credentials and no fallback that silently accepts a password.

## Try it without a cloud account

The Firebase Authentication emulator runs locally and sends no real verification emails. From the project folder, start it in one terminal:

```bash
npm exec --yes --package firebase-tools -- firebase emulators:start --only auth --project demo-campuseats
```

In another terminal:

```bash
flutter pub get
flutter run -d macos --dart-define=USE_AUTH_EMULATOR=true
```

1. Choose **Create account** and register a test email and password.
2. Open the verification link printed in the emulator terminal.
3. Return to the app and tap **I have verified my email**.
4. Try the menu, cart and checkout, then sign out from Profile.
5. Sign in with the same test credentials.

If macOS signing is not configured, run the web version instead:

```bash
flutter run -d web-server --web-port=7357 --dart-define=USE_AUTH_EMULATOR=true
```

Open the printed local URL in a browser.

The emulator must stay running. Its test accounts disappear when it stops unless you explicitly export them. Log out before restarting it.

Android emulators use `10.0.2.2` to reach your computer. Other local targets use `127.0.0.1`. For a physical device on your network, supply the host computer's reachable address with `--dart-define=AUTH_EMULATOR_HOST=...` and configure the emulator host accordingly.

## Connect a real Firebase project later

1. Create a project in the [Firebase Console](https://console.firebase.google.com/). Google Analytics is not needed for this assignment.
2. Under **Authentication**, enable **Email/Password** sign-in.
3. Install the official CLI tools and sign into your account:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

If `flutterfire` is not found on macOS, add `~/.pub-cache/bin` to your shell's PATH.

4. Run this from the project folder, replacing `YOUR_PROJECT_ID`:

```bash
flutterfire configure --project=YOUR_PROJECT_ID --platforms=android,ios,macos,web
```

This generates the real `lib/firebase_options.dart` and platform configuration. Keep the app IDs matched to this project. Do not copy Gradle versions from a lecture over the current working versions.

5. Run without the emulator flag:

```bash
flutter run -d macos
```

6. Before merging, test with an email inbox you own: register, open the verification email, recheck, sign out, sign in, and restart to confirm session restoration. Verify at least the platform required by the instructor.

macOS has outgoing networking and Keychain Sharing entitlements in this branch. Keychain Sharing requires Apple development signing. This machine currently has no code-signing identity, so the native macOS build cannot run until you add your Apple ID in Xcode and select a development team under Runner > Signing & Capabilities. Use the web command above while that is pending. For an Apple device build, configure your own development team/signing in Xcode as needed. Android has internet permission and a minimum API level of at least 24. Local HTTP is allowed only in Android debug/profile manifests for emulator use.

The generated Flutter client config contains project identifiers, not an administrator credential. Do not add service-account JSON or private keys to the repository.

## Before this branch is ready to merge

- Create/select a real Firebase project, enable Email/Password and run FlutterFire configuration.
- Test real registration and verification with an inbox you own.
- Configure Apple development signing if macOS or iOS is part of the submission.
- Get the instructor's confirmation that Firebase is required. Nothing in this branch changes that decision.

## Verification status

- Unit/widget tests cover registration, verification gating, auth failures, restored users, logout and the existing cart flow.
- The local Authentication emulator starts successfully, and the web application compiles.
- The native integration test is included, but is not verified here: the macOS build requires an Apple development signing identity that this machine does not have.
- Browser automation was unavailable, so the live browser flow still needs a manual test.
- Live Firebase configuration and a real verification-email test remain pending.

## Tests

```bash
flutter analyze
flutter test
```

With the local auth emulator running, test the actual Firebase SDK on macOS:

```bash
flutter test integration_test/auth_emulator_test.dart -d macos
```

This test creates a disposable emulator account, verifies it through the emulator's verification-code endpoint, checks login/logout, and deletes the test account. It does not use a real inbox or cloud project.

## Code guide

- `lib/main.dart`: initialize Firebase, choose cloud or explicit emulator mode.
- `lib/auth/auth_gate.dart`: listen to `authStateChanges()` and select Login, Verification or Home. The app's navigation key changes with the user/verification state to remove old routes.
- `lib/screens/login_screen.dart`: validate fields, then call Firebase sign-in.
- `lib/screens/register_screen.dart`: validate fields and matching passwords, then create the account.
- `lib/screens/verify_email_screen.dart`: send verification, reload the user and check `emailVerified`.
- `lib/auth/auth_errors.dart`: turn Firebase error codes into short messages.
- `lib/utils/form_validators.dart`: shared form validation.

The test-only `firebase_auth_mocks` dependency lets widget tests run without a cloud project. The app itself uses the real Firebase instance.

Official references: [Flutter setup](https://firebase.google.com/docs/flutter/setup), [password authentication](https://firebase.google.com/docs/auth/flutter/password-auth), [email verification](https://firebase.google.com/docs/auth/flutter/manage-users), [local Authentication emulator](https://firebase.google.com/docs/emulator-suite/connect_auth).
