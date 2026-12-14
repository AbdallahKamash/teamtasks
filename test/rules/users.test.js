import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection, doc, getDoc, getDocs, query, serverTimestamp, setDoc,
  updateDoc, where,
} from 'firebase/firestore';
import { as, createEnv, seed } from './helpers.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => { await env.clearFirestore(); });
afterAll(async () => { await env.cleanup(); });

const profile = (email) => ({
  email,
  displayName: 'Sam',
  pfp: '',
  dob: null,
  createdAt: serverTimestamp(),
});

describe('users/{uid}', () => {
  it('lets a new (unverified) user create their own profile', async () => {
    const db = as(env, 'sam', { email: 'Sam@Example.test', verified: false });
    await assertSucceeds(setDoc(doc(db, 'users/sam'), profile('sam@example.test')));
  });

  it("blocks creating someone else's profile or a mismatched email", async () => {
    const db = as(env, 'sam');
    await assertFails(setDoc(doc(db, 'users/alex'), profile('alex@example.test')));
    await assertFails(setDoc(doc(db, 'users/sam'), profile('other@example.test')));
  });

  it('blocks unknown fields such as a self-granted role', async () => {
    const db = as(env, 'sam');
    await assertFails(
      setDoc(doc(db, 'users/sam'), { ...profile('sam@example.test'), isAdmin: true }),
    );
  });

  it('lets the owner edit name, avatar and birth date but not email', async () => {
    await seed(env, (db) => setDoc(doc(db, 'users/sam'), profile('sam@example.test')));
    const db = as(env, 'sam');
    await assertSucceeds(updateDoc(doc(db, 'users/sam'), { displayName: 'Samira', pfp: 'https://x.test/a.png' }));
    await assertFails(updateDoc(doc(db, 'users/sam'), { email: 'new@example.test' }));
  });

  it("keeps profiles private: no reading others, no listing by email", async () => {
    await seed(env, (db) => setDoc(doc(db, 'users/alex'), profile('alex@example.test')));
    const db = as(env, 'sam');
    await assertFails(getDoc(doc(db, 'users/alex')));
    await assertFails(getDocs(query(collection(db, 'users'), where('email', '==', 'alex@example.test'))));
    await assertSucceeds(getDoc(doc(db, 'users/sam')));
  });
});
