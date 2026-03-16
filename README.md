# video_call_app

Flutter app: registered users list, Firestore-based "incoming video call" notification when receiver is online. Video: **sender** streams camera to a WebSocket; **receiver** shows the HTTP video feed in a WebView.

**Flow:** Caller taps Video call → Firestore `calls` doc created (`status: ringing`) → If receiver has app open, they see "Incoming video call" dialog → Accept/Decline → On Accept: **caller** sends camera to `ws://.../ws/video`, **receiver** sees `http://.../video_feed` in the app. End call updates Firestore to `ended`.

**Stream URLs** are in `lib/config/stream_config.dart`: `streamBaseUrl` (default `http://localhost:8000`). On real devices, set this to your server’s IP (e.g. `http://192.168.1.5:8000`) so both phones can reach the WebSocket and video feed.

## iOS Simulator vs real device

- **Sender (caller):** The iOS Simulator has **no camera**. The app will show “No camera (e.g. on simulator). Use a real device to send video.” To test sending video, use a **real iPhone** or use **Android** as the sender.
- **Receiver (callee):** The simulator can act as receiver and show the video feed in the WebView. If the feed doesn’t load (e.g. when using ngrok), ensure the stream server is running and the app uses a browser-like User-Agent (already set for ngrok).

## iOS: Black screen when receiving video / WebView channel errors

If the **receiver** screen is black on iOS or you see errors like `Unable to establish connection on channel: "dev.flutter.pigeon.webview_flutter_wkwebview..."` or `unregistered_view_type ... webview`:

1. **Quit the app** (stop `flutter run` with `q`).
2. **Full rebuild** (required so the native WebView plugin is linked):
   ```bash
   flutter clean
   flutter pub get
   cd ios && pod install && cd ..
   flutter run
   ```
3. On the receiver screen you can tap **"Try image fallback"** to show the stream as polling images, or **"Open in browser"** to open the video feed in Safari.

## Android build: install Java (macOS)

If `flutter run -d <device>` fails with **"Unable to locate a Java Runtime"**, install JDK 17:

```bash
brew install openjdk@17
```

Then link it and set `JAVA_HOME` (add to `~/.zshrc`):

```bash
sudo ln -sfn /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-17.jdk
echo 'export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"' >> ~/.zshrc
echo 'export JAVA_HOME="/opt/homebrew/opt/openjdk@17"' >> ~/.zshrc
source ~/.zshrc
```

Then run again:

```bash
flutter run -d 23076PC4BI
```

## Android build: SDK and NDK licenses

If the build fails with **"LicenceNotAcceptedException"** or **"NDK ... licenses not accepted"**:

1. **Use the full Android SDK** (not Homebrew’s `android-platform-tools`). Install [Android Studio](https://developer.android.com/studio) if needed; it installs the SDK at `~/Library/Android/sdk` on macOS.

2. **Accept SDK/NDK licenses** — use Flutter’s built-in command (easiest):
   ```bash
   flutter doctor --android-licenses
   ```
   Type `y` and Enter for each prompt until all are accepted.

   **If you see “sdkmanager not found” or “no such file or directory”:** install the Android SDK Command-line Tools from Android Studio:
   - Open **Android Studio** → **Settings** (or **Preferences** on Mac) → **Languages & Frameworks** → **Android SDK**.
   - Open the **SDK Tools** tab.
   - Check **Android SDK Command-line Tools (latest)** → **Apply** → wait for install.
   - Then run again: `flutter doctor --android-licenses`.

   **Option A — Install from terminal (no Android Studio GUI):** run this, then `flutter doctor --android-licenses`:
   ```bash
   export ANDROID_HOME=$HOME/Library/Android/sdk
   mkdir -p $ANDROID_HOME/cmdline-tools
   curl -o /tmp/cmdline-tools.zip https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip
   unzip -o /tmp/cmdline-tools.zip -d /tmp/cmdline-tools-unzip
   mv /tmp/cmdline-tools-unzip/cmdline-tools $ANDROID_HOME/cmdline-tools/latest
   rm -rf /tmp/cmdline-tools-unzip /tmp/cmdline-tools.zip
   flutter doctor --android-licenses
   ```
   (Type `y` for each license.)

3. **Point the project at your SDK**  
   In `android/local.properties`, `sdk.dir` should be your SDK path (e.g. `sdk.dir=/Users/vishnudas/Library/Android/sdk`). If your SDK is elsewhere, set that path.

4. Run the app again:
   ```bash
   flutter run -d 23076PC4BI
   ```

## Video call: other phone not ringing

If you tap **Video call** but the **other phone never shows an incoming call**:

1. **Both phones need internet**  
   The app uses Firestore to signal calls. If you see logs like **"Unable to resolve host firestore.googleapis.com"** or **"No address associated with hostname"**, that device has no working internet (Wi‑Fi or mobile data). Turn on data/Wi‑Fi and try again on both devices.

2. **Callee must have the app open**  
   The phone that should receive the call must have the app in the **foreground** (Contacts / Registered users screen). It does not ring in the background.

3. **Callee must have a phone number in their account**  
   Incoming calls are matched by the phone number stored in Firestore for the callee. If the callee signed in with email but their `users/{uid}` doc has no `phoneNumber`, they will not get the ring. Use the seed or sync script so each user has a `phoneNumber` in Firestore, and have the callee sign in with that account.

4. **Phone numbers must match**  
   The number you tap in the list (e.g. +919876543202 for Bob) must be **exactly** the same as the `phoneNumber` in Bob’s Firestore user doc. If you used the sync script, each user has a placeholder like +91900000001; the callee must be signed in as the user with that same number.

5. **Callee: open the app once after install/restart**  
   The app now loads the callee’s phone number from Firestore when the Contacts screen opens. If the callee never opened the app after signing in (or only had it in background), the incoming-call listener may not be active. Have the callee open the app and stay on the Registered users screen before the caller taps Video call.

6. **Firestore index for incoming calls**  
   If the app logs an error about a missing index for the `calls` collection, create a composite index in Firebase Console → Firestore → Indexes: collection `calls`, fields `calleePhone` (Ascending) and `status` (Ascending).

