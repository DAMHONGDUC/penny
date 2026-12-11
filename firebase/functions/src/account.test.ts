import assert from 'node:assert/strict';
import { test } from 'node:test';

import { recentSignInMs, signedInRecently } from './account.js';

const now = 1_800_000_000_000;

test('a sign-in a minute ago may delete the account', () => {
  assert.equal(signedInRecently(now / 1000 - 60, now), true);
});

test('a sign-in older than the window may not', () => {
  assert.equal(signedInRecently((now - recentSignInMs) / 1000 - 1, now), false);
});

test('a token without auth_time may not', () => {
  assert.equal(signedInRecently(undefined, now), false);
});
