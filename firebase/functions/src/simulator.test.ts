import assert from 'node:assert/strict';
import { test } from 'node:test';

import { checkSimulator, simulatorRefusalCode } from './simulator.js';

test('a listed account on a simulator unlocks without a signature', () => {
  assert.equal(checkSimulator('u1', null, ['u0', 'u1']), 'ok');
});

test('an account not listed is refused, as is everyone while the list is missing or not a list', () => {
  assert.equal(checkSimulator('u2', null, ['u1']), 'not-listed');
  assert.equal(checkSimulator('u1', null, undefined), 'not-listed');
  assert.equal(checkSimulator('u1', null, []), 'not-listed');
  assert.equal(checkSimulator('u1', null, 'u1'), 'not-listed');
});

test('a phone with a key has to sign, even for a listed account; an unknown device is refused', () => {
  assert.equal(checkSimulator('u1', 'key', ['u1']), 'has-key');
  assert.equal(checkSimulator('u1', undefined, ['u1']), 'not-registered');
});

test('only an unknown device is told to register again', () => {
  assert.equal(simulatorRefusalCode('not-registered'), 'failed-precondition');
  assert.equal(simulatorRefusalCode('has-key'), 'permission-denied');
  assert.equal(simulatorRefusalCode('not-listed'), 'permission-denied');
});
