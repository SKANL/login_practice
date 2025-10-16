Practice 002 - Interactive Login Form

What I changed
- Added a small auth feature under `lib/src/features/auth/` with:
  - `application/login_state.dart`
  - `application/login_cubit.dart`
  - `presentation/screens/login_screen.dart` (contains `LoginScreen` and `LoginForm` StatefulWidget)
- Replaced `lib/main.dart` to use `LoginScreen` as the home widget.
- Added a placeholder image at `assets/images/logo_app.png` and updated `pubspec.yaml` to include the `flutter_bloc` dependency and the assets folder.

How to run
1. Ensure Flutter is installed and on PATH.
2. From the project root run:

```powershell
flutter pub get
flutter run
```

What to test manually
- The login screen should show a small logo, an email field, a password field with a visibility toggle, a "Remember Me" checkbox (driven by a Cubit), and a Login button.
- Validation:
  - Email must contain an '@' to pass validation.
  - Password must be at least 6 characters.
- Tapping the visibility icon should toggle password obscuring using setState (local UI state).
- Toggling the "Remember Me" checkbox updates the Cubit state (BlocBuilder rebuilds the checkbox).

Design decisions
- Password visibility is local UI state: implemented with `StatefulWidget` + `setState()`.
- "Remember Me" is app/business state: implemented with a `LoginCubit` so it can be observed/used elsewhere.

Next steps / optional improvements
- Implement Cubit states for login flow (loading, success, failure) and use `BlocListener` to react to changes.
- Add FocusNodes and improved validation (regex) for better UX.
- Extract smaller widgets and centralize decoration styles in ThemeData.

Notes
- `flutter pub get` reported newer versions for some packages; I used a conservative pinned version for `flutter_bloc` compatible with stable Flutter SDK used here.
