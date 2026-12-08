const test = require('node:test');
const assert = require('node:assert');
const { slugify } = require('../src/slugify');

test('lowercases words', () => {
  assert.strictEqual(slugify('Hello'), 'hello');
});

test('collapses runs of separators and trims dashes', () => {
  assert.strictEqual(slugify('  Hello   World!! '), 'hello-world');
});
