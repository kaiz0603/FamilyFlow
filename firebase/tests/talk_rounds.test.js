import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  arrayRemove, deleteDoc, deleteField, doc, getDoc, serverTimestamp, setDoc, updateDoc, writeBatch,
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
  'families/f1': { name: 'F', createdBy: 'mom', createdAt: new Date() },
  'families/f1/members/mom': member('parent'),
  'families/f1/members/kid': member('child'),
});

const round = (over = {}) => ({
  cardId: 'w1',
  startedBy: 'mom',
  responses: {},
  createdAt: serverTimestamp(),
  ...over,
});
const ref = (uid, id = 'r1') => doc(db(uid), `families/f1/talkRounds/${id}`);
const seedRound = (over = {}) =>
  seed({ 'families/f1/talkRounds/r1': { ...round(over), createdAt: new Date() } });

test('members start and read talk rounds; outsiders cannot', async () => {
  await seedFamily();
  await assertSucceeds(setDoc(ref('kid'), round({ startedBy: 'kid' })));
  await assertSucceeds(getDoc(ref('mom')));
  await assertFails(getDoc(ref('stranger')));
  await assertFails(setDoc(ref('stranger', 'r2'), round({ startedBy: 'stranger' })));
});

test('a member can seal only their own answer within 1..160 chars', async () => {
  await seedFamily();
  await seedRound({ responses: { kid: 'Dinner felt calm tonight.' } });

  await assertSucceeds(updateDoc(ref('mom'), { 'responses.mom': 'Glad you shared!' }));
  // Cannot overwrite another member's answer or write empty/too-long text.
  await assertFails(updateDoc(ref('mom'), { 'responses.kid': 'Edited by mom' }));
  await assertFails(updateDoc(ref('mom'), { 'responses.mom': '' }));
  await assertFails(updateDoc(ref('mom'), { 'responses.mom': 'a'.repeat(161) }));
  await assertFails(updateDoc(ref('stranger'), { 'responses.stranger': 'Hi' }));
});

test('parent or starter can delete a talk round', async () => {
  await seedFamily();
  await seedRound({ startedBy: 'kid' });
  await assertSucceeds(deleteDoc(ref('mom')));
});

// ---- removing an answer (leaving, removal, account deletion) ----
const answers = { mom: 'Mom text', kid: 'Kid text', teen: 'Teen text' };
const clear = (by, uid, id = 'r1') => updateDoc(ref(by, id), { [`responses.${uid}`]: deleteField() });

test('a member removes their own answer, and the re-sent write still passes', async () => {
  await seedFamily();
  await seedRound({ responses: answers });
  await assertSucceeds(clear('kid', 'kid'));
  await assertSucceeds(clear('kid', 'kid')); // lost acknowledgement
});

test('a child cannot remove another answer; an outsider cannot remove any', async () => {
  await seedFamily();
  await seedRound({ startedBy: 'kid', responses: { ...answers, stranger: 'Left behind' } });
  await assertFails(clear('kid', 'mom'));
  await assertFails(clear('kid', 'teen'));
  await assertFails(clear('stranger', 'kid'));
  await assertFails(clear('stranger', 'stranger'));
});

test('a parent removes another answer, and the re-sent write still passes', async () => {
  await seedFamily();
  await seedRound({ responses: answers });
  await assertSucceeds(clear('mom', 'kid'));
  await assertSucceeds(clear('mom', 'kid')); // lost acknowledgement
});

test('removing an answer can change nothing else', async () => {
  await seedFamily();
  await seedRound({ responses: answers });
  const mom = ref('mom');
  await assertFails(updateDoc(mom, { 'responses.kid': '' }));
  await assertFails(updateDoc(mom, { 'responses.kid': null }));
  await assertFails(updateDoc(mom, { 'responses.kid': deleteField(), 'responses.teen': 'Edited' }));
  await assertFails(updateDoc(mom, { 'responses.kid': deleteField(), 'responses.dad': 'Made up' }));
  await assertFails(updateDoc(mom, { 'responses.kid': deleteField(), cardId: 'w2' }));
  await assertFails(updateDoc(mom, { responses: {} })); // one answer per write
  await assertFails(updateDoc(mom, { responses: deleteField() }));
  await assertFails(updateDoc(mom, { responses: 'gone' }));
});

// What the app sends: many rounds, then the member doc and memberIds, in one batch.
const leaveBatch = (by, uid, rounds) => {
  const b = writeBatch(db(by));
  for (let i = 0; i < rounds; i++) b.update(ref(by, `m${i}`), { [`responses.${uid}`]: deleteField() });
  b.delete(doc(db(by), `families/f1/members/${uid}`));
  b.update(doc(db(by), 'families/f1'), { memberIds: arrayRemove(uid) });
  return b.commit();
};
const seedRounds = async (n) => {
  await seedFamily();
  await seed({
    'families/f1': { name: 'F', createdBy: 'mom', createdAt: new Date(), memberIds: ['mom', 'kid'] },
    ...Object.fromEntries(Array.from({ length: n }, (_, i) =>
      [`families/f1/talkRounds/m${i}`, { ...round({ responses: answers }), createdAt: new Date() }])),
  });
};

test('a member clears a full batch of rounds while leaving', async () => {
  await seedRounds(450);
  await assertSucceeds(leaveBatch('kid', 'kid', 450));
});

test('a parent clears a full batch of rounds while removing, and can re-send it', async () => {
  await seedRounds(450);
  await assertSucceeds(leaveBatch('mom', 'kid', 450));
  await assertSucceeds(leaveBatch('mom', 'kid', 450)); // lost acknowledgement
});