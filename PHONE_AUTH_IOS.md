# Phone auth on iOS – avoid crash on simulator

When you tap "Send OTP" on the **iOS Simulator**, the app can crash with:

```text
FirebaseAuth/PhoneAuthProvider.swift:109: Fatal error: Unexpectedly found nil while implicitly unwrapping an Optional value
```

This happens because Firebase Phone Auth on iOS uses **APNs** (Apple Push Notifications). On the simulator the APNs token is nil and the SDK can crash.

## Fix 1: Dev login (no Phone Auth – use Anonymous or Email)

**Option A – Anonymous (if you have it)**  
1. [Firebase Console](https://console.firebase.google.com) → your project → **Authentication** → **Sign-in method**.
2. In the list of providers, **scroll down**. Look for **Anonymous** (often below Phone, Google, etc.). Click it and turn **Enable** on → **Save**.
3. In the app (debug build), tap **Dev login (skip phone auth)**.

**If you don’t see Anonymous**  
Some projects (e.g. with Identity Platform) use a different layout. Try: **Google Cloud Console** → your project → **Identity Platform** → **Settings** → sign-in providers. Otherwise use Option B.

**Option B – Email/Password (no Anonymous needed)**  
1. In Firebase Console → **Authentication** → **Sign-in method** → open **Email/Password** → enable it → **Save**.
2. Go to **Authentication** → **Users** → **Add user** → create e.g. `test@test.com` / `test123456`.
3. In the app (debug build), use **Dev login (email)** and sign in with that email and password.

## Fix 2: Firebase test phone numbers

1. Open [Firebase Console](https://console.firebase.google.com) → your project **videocall-4f6d9**.
2. Go to **Authentication** → **Sign-in method** → **Phone**.
3. Scroll to **Phone numbers for testing**.
4. Click **Add phone number** and add e.g.:
   - **Phone number:** `+91 1111111111` (or any number you’ll use in the app).
   - **Verification code:** `123456` (any 6 digits).
5. Save.

Then in the app:

- **Phone number:** `1111111111` (10 digits, no +91).
- After "Send OTP", enter **OTP:** `123456`.

No real SMS is sent and the APNs path is not used, so the crash is avoided.

## Alternative: real device + APNs

For real phone numbers on a **physical iPhone**:

1. In Xcode: select the **Runner** target → **Signing & Capabilities** → **+ Capability** → add **Push Notifications**.
2. In Firebase Console: **Project settings** → **Cloud Messaging** → **Apple app configuration** → upload your **APNs Authentication Key** (.p8 from Apple Developer).
3. Build and run on the **device** (not simulator). Phone auth with real SMS should work without this crash.
