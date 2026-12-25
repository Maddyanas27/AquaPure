// Loads products.json into the Firestore `products` collection.
// Uses the app's own Firebase config (from google-services.json), so it works
// while Firestore is in test mode. Run: node seed.js
import { readFileSync } from 'node:fs';
import { initializeApp } from 'firebase/app';
import { getFirestore, doc, writeBatch } from 'firebase/firestore';

const gs = JSON.parse(
  readFileSync(new URL('../mobile_app/android/app/google-services.json', import.meta.url)),
);
const app = initializeApp({
  apiKey: gs.client[0].api_key[0].current_key,
  projectId: gs.project_info.project_id,
  appId: gs.client[0].client_info.mobilesdk_app_id,
});
const db = getFirestore(app);

const products = JSON.parse(readFileSync(new URL('./products.json', import.meta.url)));
const batch = writeBatch(db);
for (const { id, imageQuery, ...data } of products) {
  batch.set(doc(db, 'products', id), data);
}
await batch.commit();
console.log(`Seeded ${products.length} products into ${gs.project_info.project_id}`);
process.exit(0);
