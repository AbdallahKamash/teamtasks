# Live Firestore rules

## Current

The deployed ruleset is [`firestore.rules`](../../firestore.rules) in this repo. It was first deployed on 2026-12-14 (guide step 68) from commit `d135879`, and redeployed the same day from `34decaa` to allow notification `params` (step 94). Deploy changes with:

```bash
cd test/rules && npm test
```

```bash
firebase deploy --only firestore:rules --project team-tasks-203
```

## Rollback

The Firebase console keeps every published ruleset. Open project `team-tasks-203`, then **Firestore Database → Rules**, open the history panel, pick the version from before 2026-12-14 and publish it.

The rules from before step 68 were not copied into this repo. The console history is the only record of them.

## What changed for users at the 2026-12-14 deploy

- **Older app builds:** they can no longer remove members or delete workspaces, because those actions wrote other users' `users_workspaces` docs. Everything else keeps working.
- **Invitations sent before 2026-12-14:** they have random ids and can't be accepted. Re-send them.
- **Inviting existing users:** someone can be invited by email only after they've opened the app once on the current version, which publishes their `email_lookup` entry.
- **Unverified accounts:** they can't read workspace data. The app already keeps them on the verify screen.
- **Not covered without Cloud Functions:** protecting a workspace's last admin, and deleting very large workspaces (over about 450 documents) in one go.
