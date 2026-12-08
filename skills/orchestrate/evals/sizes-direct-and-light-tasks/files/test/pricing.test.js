const test = require('node:test');
const assert = require('node:assert');
const { applyCoupon } = require('../src/pricing');

test('applies a percent coupon', () => {
  assert.strictEqual(applyCoupon(100, { percent: 10 }), 90);
});
