# Seed test users

Creates a few test users in Firebase Auth and Firestore so they appear in the app’s “Registered users” list.

**Why is the app user list empty?** The app reads from Firestore `users` collection, not from Firebase Authentication. So you need a document in `users/{uid}` for each user. If you only see users in Authentication:
- Run **Option 1** (seed script) to create new test users with both Auth + Firestore, or  
- Run **Sync** below to create Firestore docs for existing Auth users.

**Sync existing Auth users to Firestore** (so they appear in the app list):
```bash
cd scripts
npm run sync
```
This creates/updates a `users/{uid}` document for every user in Authentication.

**If sync fails with NOT_FOUND:** Create the Firestore database first: Firebase Console → your project → **Build → Firestore Database** → **Create database** → pick a location → Start (you can add rules in the next step).

**Deploy Firestore rules** (required for the app to read the user list). Run from the **video_call_app** folder (one level up from `scripts`):
```bash
cd ..   # from scripts/ go to video_call_app/
firebase deploy --only firestore:rules
```
Requires Firebase CLI (`npm install -g firebase-tools`) and `firebase login`. The project `videocall-4f6d9` is set in `.firebaserc`.

## Option 1: Run the Node script (recommended)

1. **Enable Firestore in your Google Cloud project**
   - Open: [Enable Cloud Firestore API](https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=videocall-4f6d9) (or use your project ID).
   - Click **Enable**. If you use Firestore from the Firebase Console, it may already be enabled.

2. **Get a Firebase service account key**
   - Open [Firebase Console](https://console.firebase.google.com) → your project
   - Project Settings (gear) → **Service accounts**
   - Click **Generate new private key** and save the JSON file

2. **Save the key for the script**
   - Put the JSON file in this folder as `serviceAccountKey.json`  
   - Or set the path: `export GOOGLE_APPLICATION_CREDENTIALS=/path/to/your-key.json`

3. **Install and run**
   ```bash
   cd scripts
   npm install
   npm run seed
   ```
   If you see `PERMISSION_DENIED: Cloud Firestore API has not been used...`, enable the Firestore API (step 1) and run `npm run seed` again.

4. **Sign in with a seed user**
   - Email: `alice@test.com`, `bob@test.com`, `carol@test.com`, or `dave@test.com`
   - Password: `Test123!`

## Option 2: Create users in Firebase Console

1. **Authentication**
   - Firebase Console → **Authentication** → **Users** → **Add user**
   - Add each user with email and password (e.g. `alice@test.com` / `Test123!`)

2. **Firestore**
   - Firebase Console → **Firestore** → **users** collection
   - For each user, add a document with **Document ID** = that user’s **UID** (from Authentication)
   - Fields:
     - `uid` (string): same as document ID
     - `email` (string): e.g. `alice@test.com`
     - `phoneNumber` (string): e.g. `+919876543201`
     - `lastSeen` (timestamp): use “Add field” → type Timestamp → e.g. now
     - `isActive` (boolean): `false`

Repeat for each test user. They will then show up in the app’s registered users list.
