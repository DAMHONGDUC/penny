import { createPublicKey, KeyObject, randomBytes, verify } from 'node:crypto';

/** A Secure Enclave P-256 public key as iOS exports it: X9.63, 0x04 || x || y, 65 bytes. */
export const x963Length = 65;
export const nonceBytes = 32;

/** Turns the X9.63 export into a key node can verify with (through a JWK, no extra library). */
export function publicKeyFromX963(base64: string): KeyObject {
  const raw = Buffer.from(base64, 'base64');

  if (raw.length !== x963Length || raw[0] !== 0x04) {
    throw new Error(`not an uncompressed P-256 point (${raw.length} bytes)`);
  }

  return createPublicKey({
    key: { kty: 'EC', crv: 'P-256', x: raw.subarray(1, 33).toString('base64url'), y: raw.subarray(33).toString('base64url') },
    format: 'jwk',
  });
}

/** `ecdsaSignatureMessageX962SHA256` on the device = SHA-256 + ECDSA with a DER signature here. */
export function verifyNonce(publicKeyBase64: string, nonce: Buffer, signatureBase64: string): boolean {
  return verify('sha256', nonce, { key: publicKeyFromX963(publicKeyBase64), dsaEncoding: 'der' }, Buffer.from(signatureBase64, 'base64'));
}

export function newNonce(): Buffer {
  return randomBytes(nonceBytes);
}
