const test = require('node:test');
const assert = require('node:assert');
const { upload } = require('../src/uploader');

test('uploads a file', async () => {
  const api = { put: async (name) => ({ name }) };
  assert.deepStrictEqual(await upload({ name: 'a.txt', bytes: [] }, api), { name: 'a.txt' });
});
