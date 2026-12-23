/** Where the accounts that may sync from a simulator are listed; written by hand in the Firebase console, denied to every client. */
export const simulatorConfigPath = 'config/simulator';

/** The document's one field: an array of Firebase uids. */
export const simulatorUidsField = 'uids';

export type SimulatorCheck = 'ok' | 'not-registered' | 'has-key' | 'not-listed';

/**
 * Whether [uid] may unlock without a signature. [publicKey] is the device's stored one: null for a simulator,
 * undefined for an unknown device. A device with a key must sign, listed or not.
 */
export function checkSimulator(uid: string, publicKey: unknown, listed: unknown): SimulatorCheck {
  if (publicKey === undefined) return 'not-registered';
  if (publicKey !== null) return 'has-key';

  return Array.isArray(listed) && listed.includes(uid) ? 'ok' : 'not-listed';
}

/** The error code of a refusal: an unknown device answers as in `issueChallenge`, so the app asks to sign in again and registers it. */
export function simulatorRefusalCode(check: Exclude<SimulatorCheck, 'ok'>): 'failed-precondition' | 'permission-denied' {
  return check === 'not-registered' ? 'failed-precondition' : 'permission-denied';
}
