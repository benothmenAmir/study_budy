# Known limitations

State after F3 (2026-12-11). Each item is known and accepted for v1.

## AI (F3)

- **App Check is debug-only.** `main.dart` uses the App Check *debug* provider in
  debug builds and Play Integrity / DeviceCheck in release builds. App Check is
  enforced for Firebase AI Logic, so:
  - every debug device or emulator must have its debug token registered in the
    console (steps below), otherwise Gemini calls fail with the App Check message;
  - release builds need the Android app registered with **Play Integrity**
    (SHA-256 fingerprint) before AI works for real users. Not done yet.
- **Not verified against the real model by an automated test.** All AI tests use
  a fake `GeminiClient`. "Summary in the note's language" (AC3) is only asked for
  in the prompt; it can only be checked on a device.
- **Model name** is a constant in `lib/core/ai/ai_config.dart`
  (`gemini-3.8-flash`, checked on the Firebase AI Logic models page on
  2026-12-11). When Google retires it, AI calls fail until it is updated
  (Remote Config would avoid a release; not used in v1).
- **Free (Spark) quota.** Under rate limits the app shows "AI is busy right now.
  Try again later." There is no automatic retry or back-off.
- **Quizzes and flashcards are not saved** (spec v1). Leaving the Study screen
  discards them; only the summary is stored on the note.
- **No streaming**: the user waits for the full answer behind a spinner.
- **F3 UI follows Material defaults**, not the Stitch screens (deadline).

- **App Check not active on web by default; Gemini calls from web may be
  rejected while AI Logic App Check is enforced.** No reCAPTCHA key is
  available, so web only uses App Check in **debug** builds started with a
  debug token (see "Run on web with AI" below). Release web builds and runs
  without a token skip App Check.

### Registering an App Check debug token (Android)

1. Run the app in debug on the device/emulator and open a note's Study screen.
2. In the logs (`flutter run` console or Android Studio *Logcat*, filter
   `DebugAppCheckProvider`), find the line
   `Enter this debug secret into the allow list in the Firebase Console for your project: <TOKEN>`.
3. Firebase console → project **study-budy1** → *Build → App Check* →
   *Apps* tab. If the Android app is not listed as registered, click it and
   register a provider (**Play Integrity**; it asks for the app's SHA-256).
4. On the Android app row, open the **⋮** menu → **Manage debug tokens** →
   **Add debug token**, give it a name and paste `<TOKEN>` → **Save**.
5. Retry *Generate* in the app (no rebuild needed). The token is per install:
   reinstalling or clearing app data creates a new one.

## Subjects and notes (F2)

- **Subject name in the title bar after a restart.** The Notes and Editor screens
  receive the subject name from the previous screen. When the app is restored
  directly on one of them, the title shows "Notes" instead of the name.
- **Writes are not awaited** (spec §7, so they queue offline). A write rejected
  by the server (e.g. security rules) is not shown to the user.
- **Legacy string colours** (`"red"`, …) are still accepted by the security rules
  for old documents; new subjects always store an int.
- **"Generated …" date of a new summary** uses the device clock until the server
  timestamp is read back.

## Run on web with AI

App Check is enforced for Firebase AI Logic and web has no reCAPTCHA key, so
Gemini works on web only in **debug** builds started with an App Check debug
token:

1. Firebase console → **study-budy1** → *App Check* → *Apps* → the **web app**
   → ⋮ → **Manage debug tokens** → **Add debug token**. Copy the token.
2. Run:

   ```bash
   flutter run -d chrome --dart-define=APP_CHECK_DEBUG_TOKEN=<token>
   ```

Never commit the token or put it in code or scripts. It is a secret: anyone who
has it can call Gemini as this app. Delete it in the console when it's no longer
needed. Without `--dart-define`, the app still starts but skips App Check on
web, and AI calls may be rejected.
