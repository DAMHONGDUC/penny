import assert from 'node:assert/strict';
import { test } from 'node:test';

import { recentSignInMs, signedInRecently, userStoragePrefix } from './account.js';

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

test('the storage prefix ends in a slash, so one uid never matches another that starts the same', () => {
  assert.equal(userStoragePrefix('abc'), 'users/abc/');
});
