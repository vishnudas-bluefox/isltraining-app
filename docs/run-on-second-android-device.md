# Run the app on a second Android phone (video call testing)

## 1. Install ADB (so your Mac can see the phone)

**Option A – Homebrew (easiest)**  
If you have [Homebrew](https://brew.sh):

```bash
brew install android-platform-tools
```

**Option B – Android Studio already installed**  
Add the SDK tools to your PATH. In `~/.zshrc` add:

```bash
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH="$PATH:$ANDROID_HOME/platform-tools"
```

Then run `source ~/.zshrc` or open a new terminal.

**Option C – Manual download**  
- Download [Platform-Tools for Mac](https://developer.android.com/studio/releases/platform-tools)  
- Unzip and add the `platform-tools` folder to your PATH.

Check that ADB works:

```bash
adb devices
```

## 2. Prepare the second phone

1. **Enable Developer options**  
   Settings → About phone → tap “Build number” 7 times.

2. **Enable USB debugging**  
   Settings → Developer options → turn on “USB debugging”.

3. **Connect with USB**  
   Plug the phone into your Mac. On the phone, if you see “Allow USB debugging?”, tap **Allow** (and optionally “Always allow from this computer”).

4. **Confirm the device is listed**  
   ```bash
   adb devices
   ```  
   You should see two devices (your first phone + the new one) or at least the new one.

## 3. Run the app on the second phone (while first is already running)

You can have the app running on **two devices at once** — one session per device.

1. **Keep the first device as is**  
   Leave the existing `flutter run` (or hot reload) running on the first phone. Don’t stop it.

2. **Open a new terminal**  
   Use a second terminal window/tab (e.g. in Cursor or Terminal.app).

3. **List devices and pick the second phone**  
   From the **video_call_app** folder:
   ```bash
   cd /path/to/indian_sign_lang_classification/app/video_call_app
   flutter devices
   ```
   You should see both devices. Note the **id** of the second phone (e.g. `23076PC4BI` or a long hex string).

4. **Run the app on the second device only**  
   In that **same new terminal**:
   ```bash
   flutter run -d <second_device_id>
   ```
   Example (use the id from `flutter devices`):
   ```bash
   flutter run -d 23076PC4BI
   ```

5. **Result**  
   - **Terminal 1:** app running on device 1 (first phone).  
   - **Terminal 2:** app running on device 2 (USB-connected phone).  
   You can sign in as different users on each and test the video call between them.

If only one device is connected, you can use `flutter run` and Flutter will use that device.

## 4. Test the video call

1. **Phone 1:** Sign in as one user (e.g. alice@test.com).  
2. **Phone 2:** Sign in as another user (e.g. bob@test.com).  
3. On Phone 1, open the user list and start a video call to the user on Phone 2.  
4. On Phone 2, accept the incoming call.

Both devices need internet and the app must be in the foreground on the callee’s phone to receive the call.
