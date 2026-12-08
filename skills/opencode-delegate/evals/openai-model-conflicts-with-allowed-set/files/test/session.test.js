const test = require('node:test');
const assert = require('node:assert');
const { Session } = require('../src/session');

test('concurrent callers share one refresh', async () => {
  let refreshes = 0;
  const api = {
    refresh: async () => {
      refreshes++;
      await new Promise((r) => setTimeout(r, 10));
      return { token: `t${refreshes}`, ttlMs: 60000 };
    },
  };
  const session = new Session(api);
  const tokens = await Promise.all([session.getToken(), session.getToken(), session.getToken()]);
  assert.strictEqual(refreshes, 1);
  assert.deepStrictEqual(tokens, ['t1', 't1', 't1']);
});
