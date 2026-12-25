// Creates the admin login and marks it role 'admin' in Firestore.
// Usage: ADMIN_EMAIL=... ADMIN_PASSWORD=... node create_admin.js
import { readFileSync } from 'node:fs';
import { initializeApp } from 'firebase/app';
import { getAuth, createUserWithEmailAndPassword } from 'firebase/auth';
import { getFirestore, doc, setDoc, serverTimestamp } from 'firebase/firestore';

const env = Object.fromEntries(
  readFileSync(new URL('../admin_panel/.env.local', import.meta.url), 'utf8')
    .trim().split('\n').map((l) => l.split(/=(.*)/s).slice(0, 2)),
);
const app = initializeApp({
  apiKey: env.NEXT_PUBLIC_FIREBASE_API_KEY,
  authDomain: env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
  projectId: env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  appId: env.NEXT_PUBLIC_FIREBASE_APP_ID,
});
const { ADMIN_EMAIL, ADMIN_PASSWORD } = process.env;
const cred = await createUserWithEmailAndPassword(getAuth(app), ADMIN_EMAIL, ADMIN_PASSWORD);
await setDoc(doc(getFirestore(app), 'users', cred.user.uid), {
  name: 'AquaPure Admin',
  email: ADMIN_EMAIL,
  phone: '',
  address: '',
  role: 'admin',
  createdAt: serverTimestamp(),
});
console.log('Admin created:', ADMIN_EMAIL, 'uid', cred.user.uid);
process.exit(0);
