import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const projectId = process.env.GCLOUD_PROJECT || process.env.FIREBASE_PROJECT_ID;
const accountId = process.argv[2]?.trim();
const action = process.argv[3]?.toLowerCase();
if (!projectId || !accountId || !['grant', 'revoke'].includes(action)) {
  console.error('Usage: FIREBASE_PROJECT_ID=your-project node admin-tools/manage-admin.mjs <firebase-auth-uid|email> grant|revoke');
  process.exit(1);
}

initializeApp({ credential: applicationDefault(), projectId });
const auth = getAuth();
// Accept UID as the primary identifier; retain email support for convenience.
const user = accountId.includes('@')
  ? await auth.getUserByEmail(accountId.toLowerCase())
  : await auth.getUser(accountId);
const wasAdmin = user.customClaims?.admin === true;
const granting = action === 'grant';
if (!granting && wasAdmin) {
  let adminCount = 0;
  let pageToken;
  do {
    const page = await auth.listUsers(1000, pageToken);
    adminCount += page.users.filter((candidate) => candidate.customClaims?.admin === true).length;
    pageToken = page.pageToken;
  } while (pageToken && adminCount < 2);
  if (adminCount <= 1) throw new Error('At least one admin must remain.');
}
await auth.setCustomUserClaims(user.uid, { ...user.customClaims, admin: granting });
await auth.revokeRefreshTokens(user.uid);
console.log(`${granting ? 'Granted' : 'Removed'} BorrowBox admin role ${granting ? 'for' : 'from'} ${user.email}. They must sign in again for the new role to take effect.`);
