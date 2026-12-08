const test = require('node:test');
const assert = require('node:assert');
const { toCsv } = require('../src/csv');

test('writes a header and one line per row', () => {
  assert.strictEqual(toCsv([{ id: 1, total: 10 }], ['id', 'total']), 'id,total\n1,10');
});

test('quotes cells with commas and quotes', () => {
  assert.strictEqual(toCsv([{ note: 'a,"b"' }], ['note']), 'note\n"a,""b"""');
});
