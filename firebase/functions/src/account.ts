/** Deleting an account needs a sign-in this recent (Apple asks the same before revoking its token). */
export const recentSignInMs = 5 * 60_000;

/** Every Storage object of one user (bill photos today), matching `firebase/storage.rules`. */
export function userStoragePrefix(uid: string): string {
  return `users/${uid}/`;
}

/** Whether an ID token's `auth_time` (seconds) is recent enough at [nowMs] to delete the account. */
export function signedInRecently(authTimeSec: unknown, nowMs: number): boolean {
  if (typeof authTimeSec !== 'number') return false;

  return nowMs - authTimeSec * 1000 <= recentSignInMs;
}
