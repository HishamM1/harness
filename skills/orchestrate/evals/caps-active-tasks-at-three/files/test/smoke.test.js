const test = require('node:test');
const assert = require('node:assert');
const { slug } = require('../src/slug');

test('slug lowercases', () => {
  assert.strictEqual(slug('Hi'), 'hi');
});
