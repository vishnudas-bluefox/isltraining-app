/**
 * Seed test users for the video call app.
 *
 * Prerequisites:
 * 1. Create a Firebase service account key:
 *    Firebase Console -> Project Settings -> Service accounts -> Generate new private key
 * 2. Save the JSON file as scripts/serviceAccountKey.json (or set GOOGLE_APPLICATION_CREDENTIALS)
 *
 * Run: node seed_users.js
 * Or:  GOOGLE_APPLICATION_CREDENTIALS=path/to/key.json node seed_users.js
 */

const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

const SEED_USERS = [
  { email: 'alice@test.com', password: 'Test123!', phoneNumber: '+919876543201', displayName: 'Alice' },
  { email: 'bob@test.com', password: 'Test123!', phoneNumber: '+919876543202', displayName: 'Bob' },
  { email: 'carol@test.com', password: 'Test123!', phoneNumber: '+919876543203', displayName: 'Carol' },
  { email: 'dave@test.com', password: 'Test123!', phoneNumber: '+919876543204', displayName: 'Dave' },
  { email: 'priya@test.com', password: 'Test123!', phoneNumber: '+919876543205', displayName: 'Priya' },
  { email: 'arjun@test.com', password: 'Test123!', phoneNumber: '+919876543206', displayName: 'Arjun' },
  { email: 'meera@test.com', password: 'Test123!', phoneNumber: '+919876543207', displayName: 'Meera' },
  { email: 'ravi@test.com', password: 'Test123!', phoneNumber: '+919876543208', displayName: 'Ravi' },
  { email: 'ananya@test.com', password: 'Test123!', phoneNumber: '+919876543209', displayName: 'Ananya' },
  { email: 'kiran@test.com', password: 'Test123!', phoneNumber: '+919876543210', displayName: 'Kiran' },
  { email: 'deepa@test.com', password: 'Test123!', phoneNumber: '+919876543211', displayName: 'Deepa' },
  { email: 'suresh@test.com', password: 'Test123!', phoneNumber: '+919876543212', displayName: 'Suresh' },
];

async function main() {
  const localKey = path.join(__dirname, 'serviceAccountKey.json');
  const keyPath = process.env.GOOGLE_APPLICATION_CREDENTIALS || localKey;
  if (!fs.existsSync(keyPath)) {
    console.error('Missing service account key. Either:');
    console.error('  1. Save your Firebase service account JSON as scripts/serviceAccountKey.json');
    console.error('  2. Or set GOOGLE_APPLICATION_CREDENTIALS to the key file path');
    console.error('');
    console.error('Get the key: Firebase Console -> Project Settings -> Service accounts -> Generate new private key');
    process.exit(1);
  }

  if (!admin.apps.length) {
    const key = keyPath === localKey ? require(keyPath) : require(path.resolve(keyPath));
    admin.initializeApp({ credential: admin.credential.cert(key) });
  }
  const auth = admin.auth();
  const db = admin.firestore();

  for (const u of SEED_USERS) {
    try {
      const user = await auth.createUser({
        email: u.email,
        password: u.password,
        emailVerified: true,
      });
      await db.collection('users').doc(user.uid).set({
        uid: user.uid,
        email: u.email,
        phoneNumber: u.phoneNumber,
        displayName: u.displayName,
        lastSeen: admin.firestore.FieldValue.serverTimestamp(),
        isActive: false,
      });
      console.log('Created:', u.displayName, '(' + u.email + ', uid:', user.uid + ')');
    } catch (e) {
      if (e.code === 'auth/email-already-exists') {
        console.log('Exists (skipped):', u.displayName, '(' + u.email + ')');
      } else {
        console.error('Error creating', u.email, e.message);
      }
    }
  }
  console.log('');
  console.log('Done. ' + SEED_USERS.length + ' seed users. Password for all: Test123!');
}

main().catch((e) => { console.error(e); process.exit(1); });
