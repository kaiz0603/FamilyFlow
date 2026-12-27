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
