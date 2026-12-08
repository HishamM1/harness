const test = require('node:test');
const assert = require('node:assert');
const { parseDuration } = require('../src/duration');

test('parses a single unit', () => {
  assert.strictEqual(parseDuration('90s'), 90000);
});

test('parses combined units', () => {
  assert.strictEqual(parseDuration('1h30m'), 5400000);
});
