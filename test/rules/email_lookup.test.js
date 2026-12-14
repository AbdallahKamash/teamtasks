import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, setDoc } from 'firebase/firestore';
import { as, createEnv, seed } from './helpers.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => { await env.clearFirestore(); });
afterAll(async () => { await env.cleanup(); });

describe('email_lookup/{email}', () => {
  it('lets a verified user publish their own address', async () => {
    const db = as(env, 'sam', { email: 'Sam@Example.test' });
    await assertSucceeds(
      setDoc(doc(db, 'email_lookup/sam@example.test'), { uid: 'sam', displayName: 'Sam' }),
    );
  });

  it("blocks unverified users and claiming someone else's address", async () => {
    const unverified = as(env, 'sam', { email: 'sam@example.test', verified: false });
    await assertFails(
      setDoc(doc(unverified, 'email_lookup/sam@example.test'), { uid: 'sam', displayName: 'Sam' }),
    );
    const db = as(env, 'sam', { email: 'sam@example.test' });
    await assertFails(
      setDoc(doc(db, 'email_lookup/alex@example.test'), { uid: 'sam', displayName: 'Sam' }),
    );
    await assertFails(
      setDoc(doc(db, 'email_lookup/sam@example.test'), { uid: 'alex', displayName: 'Sam' }),
    );
  });

  it('allows fetching one address but not listing them', async () => {
    await seed(env, (db) =>
      setDoc(doc(db, 'email_lookup/alex@example.test'), { uid: 'alex', displayName: 'Alex' }),
    );
    const db = as(env, 'sam');
    await assertSucceeds(getDoc(doc(db, 'email_lookup/alex@example.test')));
    await assertFails(getDocs(collection(db, 'email_lookup')));
    await assertFails(getDoc(doc(as(env, 'x', { verified: false }), 'email_lookup/alex@example.test')));
  });
});
