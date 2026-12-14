import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { assertFails } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc } from 'firebase/firestore';
import { anonymous, as, createEnv } from './helpers.js';

let env;
beforeAll(async () => { env = await createEnv(); });
beforeEach(async () => { await env.clearFirestore(); });
afterAll(async () => { await env.cleanup(); });

describe('default deny', () => {
  it('blocks signed-out reads and writes to unknown paths', async () => {
    const db = anonymous(env);
    await assertFails(getDoc(doc(db, 'anything/x')));
    await assertFails(setDoc(doc(db, 'anything/x'), { a: 1 }));
  });

  it('blocks signed-in access to unknown paths', async () => {
    const db = as(env, 'alice');
    await assertFails(getDoc(doc(db, 'anything/x')));
  });
});
