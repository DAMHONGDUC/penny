import assert from 'node:assert/strict';
import { generateKeyPairSync, sign } from 'node:crypto';
import { test } from 'node:test';

import { Challenge, checkChallenge, unlockClaims } from './challenge.js';
import { newNonce, publicKeyFromX963, verifyNonce } from './device_crypto.js';

/** A P-256 pair with its public half exported the way the Secure Enclave does (X9.63). */
function devicePair() {
  const { privateKey, publicKey } = generateKeyPairSync('ec', { namedCurve: 'P-256' });
  const jwk = publicKey.export({ format: 'jwk' });
  const x963 = Buffer.concat([Buffer.from([0x04]), Buffer.from(jwk.x!, 'base64url'), Buffer.from(jwk.y!, 'base64url')]);

  return { privateKey, publicKey: x963.toString('base64') };
}

test('a DER signature of the nonce verifies against the X9.63 key', () => {
  const pair = devicePair();
  const nonce = newNonce();
  const signature = sign('sha256', nonce, { key: pair.privateKey, dsaEncoding: 'der' }).toString('base64');

  assert.equal(verifyNonce(pair.publicKey, nonce, signature), true);
});

test('another nonce or another device does not verify', () => {
  const pair = devicePair();
  const other = devicePair();
  const nonce = newNonce();
  const signature = sign('sha256', nonce, { key: pair.privateKey, dsaEncoding: 'der' }).toString('base64');

  assert.equal(verifyNonce(pair.publicKey, newNonce(), signature), false);
  assert.equal(verifyNonce(other.publicKey, nonce, signature), false);
});

test('a key that is not a 65-byte uncompressed point is refused', () => {
  assert.throws(() => publicKeyFromX963(Buffer.alloc(33, 2).toString('base64')));
});

test('a challenge answers once, for its own user, before it expires', () => {
  const challenge: Challenge = { uid: 'u1', deviceId: 'd1', nonce: 'n', expiresAtMs: 1_000, used: false };

  assert.equal(checkChallenge(challenge, 'u1', 999), 'ok');
  assert.equal(checkChallenge(undefined, 'u1', 0), 'missing');
  assert.equal(checkChallenge(challenge, 'u2', 0), 'wrong-user');
  assert.equal(checkChallenge({ ...challenge, used: true }, 'u1', 0), 'used');
  assert.equal(checkChallenge(challenge, 'u1', 1_001), 'expired');
});

test('the claims carry the device and the unlock time in seconds', () => {
  assert.deepEqual(unlockClaims('d1', 1_700_000_000_999), { deviceId: 'd1', unlockedAt: 1_700_000_000 });
});
