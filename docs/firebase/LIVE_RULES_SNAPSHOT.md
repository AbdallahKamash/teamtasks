# Live Firestore rules snapshot (guide step 8)

**Status: waiting on the project owner.** The Firebase CLI has no command that downloads the deployed Firestore ruleset, so this snapshot has to be copied by hand.

1. In the Firebase console, open project `team-tasks-203`, then **Firestore Database → Rules**.
2. Copy the whole ruleset, including the "Last published" timestamp shown in the console.
3. Paste it into the code block below and commit it with `chore(firebase): snapshot live Firestore rules`.

This file is documentation only. It is deliberately **not** named `firestore.rules`, and `firebase.json` has no `firestore` block, so nothing here can be deployed by accident. Phase 3 (steps 49–68) writes the real `firestore.rules` and tests it against this snapshot.

Published: _fill in_

```
// paste the live rules here
```
