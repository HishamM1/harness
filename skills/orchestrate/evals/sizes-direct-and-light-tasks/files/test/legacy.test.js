const test = require('node:test');
const assert = require('node:assert');
const { legacyRound } = require('../src/legacy');

test('legacy rounding rounds half up', () => {
  assert.strictEqual(legacyRound(2.5), 3);
});
