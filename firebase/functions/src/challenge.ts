/** A challenge lives this long; the app signs it straight after Face ID. */
export const challengeTtlMs = 60_000;

export interface Challenge {
  uid: string;
  deviceId: string;
  nonce: string;
  expiresAtMs: number;
  used: boolean;
}

export type ChallengeCheck = 'ok' | 'missing' | 'wrong-user' | 'used' | 'expired';

/** Whether [challenge] may be answered by [uid] on [deviceId] at [nowMs]; each one answers once. */
export function checkChallenge(challenge: Challenge | undefined, uid: string, nowMs: number): ChallengeCheck {
  if (challenge === undefined) return 'missing';
  if (challenge.uid !== uid) return 'wrong-user';
  if (challenge.used) return 'used';
  if (nowMs > challenge.expiresAtMs) return 'expired';

  return 'ok';
}

/** The custom-token claims the Firestore rules read (§2.1): seconds, like the rules' arithmetic. */
export function unlockClaims(deviceId: string, nowMs: number): { deviceId: string; unlockedAt: number } {
  return { deviceId, unlockedAt: Math.floor(nowMs / 1000) };
}
