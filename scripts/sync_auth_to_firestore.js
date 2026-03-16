/**
 * Sync Firebase Authentication users to Firestore "users" collection.
 * The app shows the user list from Firestore, not from Auth. If you created
 * users in Authentication (Console or otherwise) but the app list is empty,
 * run this script to create the matching Firestore documents.
 *
 * Usage: node sync_auth_to_firestore.js
 * (Uses scripts/serviceAccountKey.json or GOOGLE_APPLICATION_CREDENTIALS)
 */

const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

async function main() {
  const localKey = path.join(__dirname, 'serviceAccountKey.json');
  const keyPath = process.env.GOOGLE_APPLICATION_CREDENTIALS || localKey;
  if (!fs.existsSync(keyPath)) {
    console.error('Missing service account key. Save it as scripts/serviceAccountKey.json');
    process.exit(1);
  }

  if (!admin.apps.length) {
    const key = keyPath === localKey ? require(keyPath) : require(path.resolve(keyPath));
    admin.initializeApp({ credential: admin.credential.cert(key) });
  }
  const auth = admin.auth();
  const db = admin.firestore();

  const list = await auth.listUsers(1000);
  console.log('Found', list.users.length, 'user(s) in Authentication.');

  for (let i = 0; i < list.users.length; i++) {
    const u = list.users[i];
    const uid = u.uid;
    const email = u.email || '';
    // Placeholder phone so they show in app list (app filters out empty phone)
    const phoneNumber = '+9190000000' + String(i + 1).padStart(2, '0');
    const ref = db.collection('users').doc(uid);
    let snap;
    try {
      snap = await ref.get();
    } catch (err) {
      if (err.code === 5 || (err.message && err.message.includes('NOT_FOUND'))) {
        console.error('');
        console.error('Firestore database not found. Create it first:');
        console.error('  1. Open https://console.firebase.google.com → your project');
        console.error('  2. Go to Build → Firestore Database → Create database');
        console.error('  3. Choose a location and start in production mode (you can add rules next).');
        console.error('  4. Run this script again.');
        process.exit(1);
      }
      throw err;
    }
    const data = {
      uid,
      email,
      phoneNumber: snap.exists && snap.data().phoneNumber ? snap.data().phoneNumber : phoneNumber,
      lastSeen: admin.firestore.FieldValue.serverTimestamp(),
      isActive: snap.exists ? (snap.data().isActive === true) : false,
    };
    await ref.set(data, { merge: true });
    console.log('Synced:', email || uid, '-> users/' + uid);
  }

  console.log('Done. Open the app and refresh the user list.');
}

main().catch((e) => { console.error(e); process.exit(1); });
