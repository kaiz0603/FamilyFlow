import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc,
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
  'families/f1': { name: 'F', createdBy: 'mom', createdAt: new Date(), memberIds: ['mom', 'kid', 'kid2'] },
  'families/f1/members/mom': member('parent'),
  'families/f1/members/kid': member('child'),
  'families/f1/members/kid2': member('child'),
});

const moodDoc = (uid, over = {}) => ({
  uid,
  date: '2026-12-27',
  mood: 'sunny',
  need: null,
  note: '',
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...over,
});

const ref = (actorUid, id = '2026-12-27_kid') =>
  doc(db(actorUid), `families/f1/moodCheckIns/${id}`);

const seedMood = (uid = 'kid', over = {}) => {
  const data = { ...moodDoc(uid, over), createdAt: new Date(), updatedAt: new Date() };
  return seed({ [`families/f1/moodCheckIns/${data.date}_${uid}`]: data });
};

test('members create and read their own daily mood check-in; outsiders cannot', async () => {
  await seedFamily();
  await assertSucceeds(setDoc(ref('kid', '2026-12-27_kid'), moodDoc('kid', { mood: 'stormy', need: 'space', note: 'Hard test' })));
  await assertSucceeds(getDoc(ref('mom', '2026-12-27_kid')));
  await assertFails(getDoc(ref('stranger', '2026-12-27_kid')));
  await assertFails(setDoc(ref('stranger', '2026-12-27_stranger'), moodDoc('stranger')));
});

test('doc id, uid, mood, need, date, note length, and exact keys are enforced', async () => {
  await seedFamily();
  // Cannot spoof another member or mismatch the doc id.
  await assertFails(setDoc(ref('mom', '2026-12-27_kid'), moodDoc('kid')));
  await assertFails(setDoc(ref('kid', '2026-12-27_mom'), moodDoc('kid')));
  await assertFails(setDoc(ref('kid', 'custom_id'), moodDoc('kid')));
  // Invalid values or bounds.
  await assertFails(setDoc(ref('kid'), moodDoc('kid', { mood: 'ecstatic' })));
  await assertFails(setDoc(ref('kid'), moodDoc('kid', { need: 'money' })));
  await assertFails(setDoc(ref('kid'), moodDoc('kid', { date: '27/12/2026' })));
  await assertFails(setDoc(ref('kid'), moodDoc('kid', { note: 'x'.repeat(121) })));
  await assertFails(setDoc(ref('kid'), moodDoc('kid', { extra: 1 })));
  // Client timestamp rejected.
  await assertFails(setDoc(ref('kid'), moodDoc('kid', { createdAt: new Date() })));
});

test('owner updates own check-in (setDoc upsert, replay, updateDoc); cannot mutate date or edit others', async () => {
  await seedFamily();
  await assertSucceeds(setDoc(ref('kid'), moodDoc('kid', { mood: 'rainy' })));
  // Re-sending setDoc updates mood/need/note seamlessly (also covers lost-ack replays).
  await assertSucceeds(setDoc(ref('kid'), moodDoc('kid', { mood: 'partly_cloudy', need: 'listen', note: 'Feeling better' })));
  await assertSucceeds(updateDoc(ref('kid'), { mood: 'tired', note: '', updatedAt: serverTimestamp() }));
  // Cannot mutate date or edit another member's check-in.
  await assertFails(updateDoc(ref('kid'), { date: '2026-12-28', updatedAt: serverTimestamp() }));
  await assertFails(setDoc(ref('mom', '2026-12-27_kid'), moodDoc('kid', { mood: 'sunny' })));
  await assertFails(updateDoc(ref('mom', '2026-12-27_kid'), { mood: 'sunny', updatedAt: serverTimestamp() }));
});

test('owner or parent deletes a check-in; another child or outsider cannot', async () => {
  await seedFamily();
  await seedMood('kid');
  await assertFails(deleteDoc(ref('kid2')));
  await assertFails(deleteDoc(ref('stranger')));
  await assertSucceeds(deleteDoc(ref('mom'))); // parent removing member or dissolving family
  await seedMood('kid');
  await assertSucceeds(deleteDoc(ref('kid'))); // owner clearing own check-in
});
