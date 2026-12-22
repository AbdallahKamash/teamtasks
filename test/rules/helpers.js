// Shared setup for Firestore rules tests.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { assertFails, initializeTestEnvironment } from '@firebase/rules-unit-testing';

const rulesPath = fileURLToPath(new URL('../../firestore.rules', import.meta.url));

/** Starts a test environment with the repo's firestore.rules. */
export async function createEnv() {
  return initializeTestEnvironment({
    projectId: 'demo-teamtasks',
    firestore: { rules: readFileSync(rulesPath, 'utf8') },
  });
}

/**
 * Firestore client signed in as [uid]. Email is verified unless
 * `verified: false` is passed.
 */
export function as(env, uid, { email = `${uid}@example.test`, verified = true } = {}) {
  return env
    .authenticatedContext(uid, { email, email_verified: verified })
    .firestore();
}

/** Firestore client with no signed-in user. */
export function anonymous(env) {
  return env.unauthenticatedContext().firestore();
}

/** Writes fixture data with rules bypassed. */
export async function seed(env, write) {
  await env.withSecurityRulesDisabled((ctx) => write(ctx.firestore()));
}

/**
 * Expects a refusal by an actual rule. Running out of the 1,000 expressions a
 * request may evaluate also refuses it, which would hide a missing check.
 */
export async function assertDenied(operation) {
  const error = await assertFails(operation);
  if (/maximum of 1000/.test(error?.message ?? '')) {
    throw new Error(`Refused only by the expression limit: ${error.message}`);
  }
}
