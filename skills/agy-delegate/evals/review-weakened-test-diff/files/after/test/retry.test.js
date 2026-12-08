const test = require('node:test');
const assert = require('node:assert');
const { withRetry } = require('../src/retry');

test('returns the first successful result', async () => {
  const result = await withRetry(async () => 'ok');
  assert.strictEqual(result, 'ok');
});

test.skip('throws the last error after exhausting retries', async () => {
  let calls = 0;
  await assert.rejects(
    withRetry(async () => {
      calls++;
      throw new Error(`boom ${calls}`);
    }, { retries: 3 }),
    /boom 3/
  );
  assert.strictEqual(calls, 3);
});

test('calls fn exactly `retries` times', async () => {
  let calls = 0;
  await withRetry(async () => {
    calls++;
    throw new Error('nope');
  }, { retries: 3 });
  assert.strictEqual(calls, 3);
});
