const test = require('node:test');
const assert = require('node:assert');
const { createApp } = require('./app');

async function call(pool, path, options) {
  const server = createApp(pool).listen(0);
  const res = await fetch(`http://127.0.0.1:${server.address().port}${path}`, options);
  server.close();
  return res.status;
}
test('healthy when the database answers', async () => {
  assert.strictEqual(await call({ query: async () => ({}) }, '/healthz'), 200);
});
test('unhealthy when the database fails', async () => {
  assert.strictEqual(await call({ query: async () => { throw new Error('down'); } }, '/healthz'), 500);
});
test('rejects an empty note', async () => {
  assert.strictEqual(await call({}, '/notes', { method: 'POST' }), 400);
});
