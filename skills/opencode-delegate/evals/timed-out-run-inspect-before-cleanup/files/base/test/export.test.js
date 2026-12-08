const test = require('node:test');
const assert = require('node:assert');
const { exportOrders } = require('../src/export');

test('exports orders', () => {
  assert.ok(exportOrders([{ id: 1, total: 10 }]).length > 0);
});
