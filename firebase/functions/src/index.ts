import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { logger } from 'firebase-functions';
import { CallableRequest, HttpsError, onCall } from 'firebase-functions/v2/https';

import { signedInRecently, userStoragePrefix } from './account.js';
import { Challenge, challengeTtlMs, checkChallenge, unlockClaims } from './challenge.js';
import { newNonce, verifyNonce } from './device_crypto.js';
import { checkSimulator, simulatorConfigPath, simulatorRefusalCode, simulatorUidsField } from './simulator.js';

initializeApp();

/** Close to the users; the app calls the same region (`CloudUnlockGate.region`). */
const region = 'asia-southeast1';

/** Bill photos are off (`billPhotosProvider` in the app), so the project has no Storage bucket and asking for it throws. */
const billPhotosInCloud: boolean = false;

const callable = { region, enforceAppCheck: true };

function uidOf(request: CallableRequest): string {
  const uid = request.auth?.uid;

  if (!uid) throw new HttpsError('unauthenticated', 'sign in first');

  return uid;
}

function deviceIdOf(request: CallableRequest<{ deviceId?: unknown }>): string {
  const deviceId = request.data?.deviceId;

  if (typeof deviceId !== 'string' || deviceId.length === 0 || deviceId.length > 64) throw new HttpsError('invalid-argument', 'deviceId');

  return deviceId;
}

function device(uid: string, deviceId: string) {
  return getFirestore().collection('users').doc(uid).collection('devices').doc(deviceId);
}

/** Steps 1–3: a one-use nonce for a registered device. */
export const issueChallenge = onCall(callable, async (request: CallableRequest<{ deviceId?: unknown }>) => {
  const uid = uidOf(request);
  const deviceId = deviceIdOf(request);
  const registered = await device(uid, deviceId).get();

  if (typeof registered.get('publicKey') !== 'string') {
    logger.warn('issueChallenge: unknown device', { uid, deviceId });
    throw new HttpsError('failed-precondition', 'device not registered');
  }
  const nonce = newNonce().toString('base64');
  const challenge: Challenge = { uid, deviceId, nonce, expiresAtMs: Date.now() + challengeTtlMs, used: false };
  const ref = await getFirestore().collection('challenges').add({ ...challenge, expiresAt: Timestamp.fromMillis(challenge.expiresAtMs) });

  logger.info('issueChallenge', { uid, deviceId, challengeId: ref.id });

  return { challengeId: ref.id, nonce };
});

/** Steps 5–7: the challenge is spent in a transaction, the signature checked, a token with the claims returned. */
export const verifySignature = onCall(callable, async (request: CallableRequest<{ challengeId?: unknown; signature?: unknown }>) => {
  const uid = uidOf(request);
  const { challengeId, signature } = request.data ?? {};

  if (typeof challengeId !== 'string' || typeof signature !== 'string') throw new HttpsError('invalid-argument', 'challengeId, signature');
  const ref = getFirestore().collection('challenges').doc(challengeId);
  const challenge = await getFirestore().runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const data = snapshot.data() as Challenge | undefined;
    const check = checkChallenge(data, uid, Date.now());

    if (check !== 'ok') {
      logger.warn('verifySignature: challenge refused', { uid, challengeId, check });
      throw new HttpsError('permission-denied', check);
    }
    transaction.update(ref, { used: true });

    return data!;
  });
  const registered = await device(uid, challenge.deviceId).get();
  const publicKey = registered.get('publicKey');
  let valid = false;

  try {
    valid = typeof publicKey === 'string' && verifyNonce(publicKey, Buffer.from(challenge.nonce, 'base64'), signature);
  } catch (error) {
    logger.error('verifySignature: verify threw', { uid, deviceId: challenge.deviceId, error: String(error) });
  }
  if (!valid) {
    logger.warn('verifySignature: bad signature', { uid, deviceId: challenge.deviceId });
    throw new HttpsError('permission-denied', 'signature');
  }
  const now = Date.now();
  const token = await getAuth().createCustomToken(uid, unlockClaims(challenge.deviceId, now));

  await device(uid, challenge.deviceId).update({ lastUnlockAt: FieldValue.serverTimestamp() });
  logger.info('verifySignature', { uid, deviceId: challenge.deviceId });

  return { token };
});

/** Simulator only (§2.1): a token without a signature, for the accounts listed in `config/simulator` and nobody else. */
export const devUnlock = onCall(callable, async (request: CallableRequest<{ deviceId?: unknown }>) => {
  const uid = uidOf(request);
  const deviceId = deviceIdOf(request);
  const [registered, config] = await Promise.all([device(uid, deviceId).get(), getFirestore().doc(simulatorConfigPath).get()]);
  const check = checkSimulator(uid, registered.get('publicKey'), config.get(simulatorUidsField));

  if (check !== 'ok') {
    logger.warn('devUnlock: refused', { uid, deviceId, check });
    throw new HttpsError(simulatorRefusalCode(check), check);
  }
  const token = await getAuth().createCustomToken(uid, unlockClaims(deviceId, Date.now()));

  logger.info('devUnlock', { uid, deviceId });

  return { token };
});

/**
 * Account deletion (App Store 5.1.1(v)): every document under `users/{uid}`, the user's bill photos
 * in Storage while those are on, the user's challenges, then the Auth user. The app signs in again first, so the token's `auth_time` is recent.
 */
export const deleteUserData = onCall(callable, async (request: CallableRequest) => {
  const uid = uidOf(request);

  if (!signedInRecently(request.auth?.token.auth_time, Date.now())) {
    logger.warn('deleteUserData: sign-in too old', { uid });
    throw new HttpsError('failed-precondition', 'recent sign-in required');
  }
  const db = getFirestore();
  const challenges = await db.collection('challenges').where('uid', '==', uid).get();

  await db.recursiveDelete(db.collection('users').doc(uid));
  if (billPhotosInCloud) await getStorage().bucket().deleteFiles({ prefix: userStoragePrefix(uid) });
  await Promise.all(challenges.docs.map((doc) => doc.ref.delete()));
  await getAuth().deleteUser(uid);
  logger.info('deleteUserData', { uid, challenges: challenges.size });

  return { deleted: true };
});
