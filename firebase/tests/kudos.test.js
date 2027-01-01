import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  arrayRemove, collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc, writeBatch,
} from 'firebase/firestore';
import { testEnv } from './helpers.js';

let env;
let dbs = new Map();
before(async () => { env = await testEnv(); });
beforeEach(() => { dbs = new Map(); return env.clearFirestore(); });
after(() => env.cleanup());

const db = (uid) => {
  if (!dbs.has(uid)) dbs.set(uid, env.authenticatedContext(uid).firestore());
  return dbs.get(uid);
};
const seed = (data) => env.withSecurityRulesDisabled(async (ctx) => {
  for (const [path, value] of Object.entries(data)) await setDoc(doc(ctx.firestore(), path), value);
});
const member = (role) => ({ role, displayName: role, joinedAt: new Date() });

const seedFamily = () => seed({
  'families/f1': { name: 'F', createdBy: 'mom', createdAt: new Date(), memberIds: ['mom', 'kid', 'teen'] },
  'families/f1/members/mom': member('parent'),
  'families/f1/members/kid': member('child'),
  'families/f1/members/teen': member('child'),
});

const kudos = (over = {}) => ({
  fromUid: 'kid', toUid: 'mom', text: 'Thank you for dinner', createdAt: serverTimestamp(), ...over,
});
const ref = (uid, id = 'k1') => doc(db(uid), `families/f1/kudos/${id}`);
const seedKudo = (over = {}, id = 'k1') =>
  seed({ [`families/f1/kudos/${id}`]: { ...kudos(over), createdAt: new Date() } });

test('members send and read kudos; outsiders cannot', async () => {
  await seedFamily();
  await assertSucceeds(setDoc(ref('kid'), kudos()));
  await assertSucceeds(setDoc(ref('kid', 'k2'), kudos({ toUid: 'teen' })));
  await assertSucceeds(setDoc(ref('mom', 'k3'), kudos({ fromUid: 'mom', toUid: 'kid' })));
  await assertSucceeds(getDoc(ref('teen')));
  await assertSucceeds(getDocs(collection(db('teen'), 'families/f1/kudos')));
  await assertFails(getDoc(ref('stranger')));
  await assertFails(getDocs(collection(db('stranger'), 'families/f1/kudos')));
  await assertFails(setDoc(ref('stranger', 'k4'), kudos({ fromUid: 'stranger' })));
});

test('the sender is the caller and the recipient another member', async () => {
  await seedFamily();
  await assertFails(setDoc(ref('kid'), kudos({ fromUid: 'teen' })));
  await assertFails(setDoc(ref('kid'), kudos({ toUid: 'kid' })));
  await assertFails(setDoc(ref('kid'), kudos({ toUid: 'stranger' })));
  await assertFails(setDoc(ref('kid'), kudos({ toUid: 5 })));
});

test('text is 1..120 characters and the shape is exact', async () => {
  await seedFamily();
  await assertSucceeds(setDoc(ref('kid', 'max'), kudos({ text: 'a'.repeat(120) })));
  // size() counts UTF-16 units, like String.length in Dart.
  await assertSucceeds(setDoc(ref('kid', 'emoji'), kudos({ text: '🎉'.repeat(60) })));
  await assertFails(setDoc(ref('kid'), kudos({ text: '' })));
  await assertFails(setDoc(ref('kid'), kudos({ text: 'a'.repeat(121) })));
  await assertFails(setDoc(ref('kid'), kudos({ text: 5 })));
  await assertFails(setDoc(ref('kid'), kudos({ points: 1 })));
  const { text, ...noText } = kudos();
  await assertFails(setDoc(ref('kid'), noText));
  await assertFails(setDoc(ref('kid'), kudos({ createdAt: new Date() })));
});

test('only the re-sent create of the sender may update', async () => {
  await seedFamily();
  await seedKudo();
  await assertSucceeds(setDoc(ref('kid'), kudos())); // lost acknowledgement
  await assertFails(updateDoc(ref('kid'), { text: 'Edited' }));
  await assertFails(updateDoc(ref('kid'), { toUid: 'teen' }));
  await assertFails(updateDoc(ref('mom'), { createdAt: serverTimestamp() }));
});

test('the sender, the recipient and a parent delete kudos; others cannot', async () => {
  await seedFamily();
  for (const uid of ['kid', 'teen', 'mom']) {
    await seedKudo({ toUid: 'teen' }, uid);
    await assertSucceeds(deleteDoc(ref(uid, uid)));
  }
  await seedKudo();
  await assertFails(deleteDoc(ref('teen')));
  await assertFails(deleteDoc(ref('stranger')));
});

// What the app sends: many kudos, then the member doc and memberIds, in one batch.
// None involves mom, so a removing parent takes the longest path through the rule.
const seedKudos = async (n) => {
  await seedFamily();
  await seed(Object.fromEntries(Array.from({ length: n }, (_, i) => [
    `families/f1/kudos/m${i}`,
    { ...kudos(i % 2 ? { toUid: 'teen' } : { fromUid: 'teen', toUid: 'kid' }), createdAt: new Date() },
  ])));
};
const goBatch = (by, uid, n) => {
  const b = writeBatch(db(by));
  for (let i = 0; i < n; i++) b.delete(ref(by, `m${i}`));
  b.delete(doc(db(by), `families/f1/members/${uid}`));
  b.update(doc(db(by), 'families/f1'), { memberIds: arrayRemove(uid) });
  return b.commit();
};

test('a member deletes a full batch of kudos while leaving', async () => {
  await seedKudos(450);
  await assertSucceeds(goBatch('kid', 'kid', 450));
});

test('a parent deletes a full batch while removing, and can re-send it', async () => {
  await seedKudos(450);
  await assertSucceeds(goBatch('mom', 'kid', 450));
  await assertSucceeds(goBatch('mom', 'kid', 450)); // lost acknowledgement
});
