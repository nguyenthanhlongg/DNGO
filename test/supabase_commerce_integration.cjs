const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const http = require('node:http');
const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { randomUUID } = require('node:crypto');
const test = require('node:test');

const pgModule = process.env.DNGO_PGLITE_PATH;
const options = { skip: !pgModule && 'Set DNGO_PGLITE_PATH to the installed @electric-sql/pglite package' };

async function listen(server) {
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  return server.address().port;
}

test('Supabase SQL persists real checkout across restarts and protects transactions', options, async t => {
  const { PGlite } = require(pgModule);
  const db = new PGlite();
  t.after(() => db.close());
  await db.exec('create role anon; create role authenticated; create role service_role bypassrls;');
  const sql = await fs.readFile(new URL('../supabase/migrations/202612100001_commerce.sql', require('node:url').pathToFileURL(__filename)), 'utf8');
  await db.exec(sql);
  await db.exec('set role anon;');
  await assert.rejects(db.query('select public.dngo_load_commerce($1)', ['test']), /permission denied/);
  await assert.rejects(db.query('select * from public.dngo_orders'), /permission denied/);
  await db.exec('set role service_role;');

  const projectKey = 'sb_secret_dngo_test';
  const stateId = 'test';
  let failNextWrite = false;
  let loseNextReply = false;
  const rest = http.createServer(async (req, res) => {
    assert.equal(req.headers.apikey, projectKey);
    try {
      const chunks = [];
      for await (const chunk of req) chunks.push(chunk);
      const params = JSON.parse(Buffer.concat(chunks).toString());
      let rows;
      if (req.url === '/rest/v1/rpc/dngo_load_commerce') {
        ({ rows } = await db.query('select public.dngo_load_commerce($1) as result', [params.p_id]));
      } else if (req.url === '/rest/v1/rpc/dngo_save_commerce') {
        if (failNextWrite) {
          failNextWrite = false;
          res.writeHead(500).end();
          return;
        }
        ({ rows } = await db.query('select public.dngo_save_commerce($1, $2, $3, $4) as result',
          [params.p_id, params.p_expected, params.p_revision, params.p_state]));
        if (loseNextReply) {
          loseNextReply = false;
          res.destroy();
          return;
        }
      } else {
        res.writeHead(404).end();
        return;
      }
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(rows[0].result));
    } catch (error) {
      res.writeHead(500).end(error.message);
    }
  });
  const restPort = await listen(rest);
  t.after(() => new Promise(resolve => rest.close(resolve)));
  const probe = http.createServer();
  const port = await listen(probe);
  await new Promise(resolve => probe.close(resolve));

  let server;
  const stop = async () => {
    if (server?.exitCode === null && server?.signalCode === null) {
      const stopped = once(server, 'exit');
      server.kill();
      await stopped;
    }
  };
  t.after(stop);

  async function request(path, { method = 'GET', body, token, status = 200 } = {}) {
    const response = await fetch(`http://127.0.0.1:${port}${path}`, {
      method,
      headers: { 'Content-Type': 'application/json', ...(token && { Authorization: 'Bearer ' + token }) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const data = await response.json();
    assert.equal(response.status, status, JSON.stringify(data));
    return data;
  }

  async function start() {
    server = spawn(process.execPath, [require.resolve('../mock_server.js')], {
      env: {
        ...process.env,
        DNGO_PORT: String(port),
        DNGO_HOST: '127.0.0.1',
        SUPABASE_URL: `http://127.0.0.1:${restPort}`,
        SUPABASE_SECRET_KEY: projectKey,
        DNGO_SUPABASE_STATE_ID: stateId,
        DNGO_STORAGE: 'supabase',
        DNGO_IMPORT_STATE_FILE: '',
        DNGO_STATE_FILE: ':memory:',
      },
      stdio: ['ignore', 'ignore', 'pipe'],
    });
    let stderr = '';
    server.stderr.on('data', buf => { stderr += buf; });
    for (let i = 0; i < 60 && server.exitCode === null; i++) {
      try {
        assert.equal((await request('/health')).storage, 'supabase');
        return;
      } catch (_) {
        await new Promise(resolve => setTimeout(resolve, 50));
      }
    }
    throw new Error('DNGO could not start: ' + stderr);
  }

  const login = async username => (await request('/api/auth/login', {
    method: 'POST', body: { username, password: 'demo123' },
  })).token;
  await start();
  const buyer = await login('nguoimua');
  const seller = await login('nguoiban');
  const add = () => request('/api/buyer/cart/items', {
    method: 'POST', token: buyer,
    body: { ingredient_id: 'NL01', stall_id: 'GH01', cart_quantity: 1 },
  });
  const checkout = status => request('/api/buyer/cart/checkout', { method: 'POST', token: buyer, status });
  const stock = async () => (await request('/api/buyer/nguyen-lieu/NL01')).sellers.data
    .find(offer => offer.ma_gian_hang === 'GH01').so_luong_ban;
  const initial = await stock();
  await Promise.all([add(), add()]);
  failNextWrite = true;
  await checkout(503);
  assert.equal(await stock(), initial);
  loseNextReply = true;
  const { order_id: orderId } = await checkout(200);
  assert.equal(await stock(), initial - 2);
  await request('/api/seller/orders/' + orderId + '/confirm', { method: 'POST', token: seller });

  const { rows: [saved] } = await db.query('select public.dngo_load_commerce($1) as value', [stateId]);
  const { revision, state } = saved.value;
  assert.equal(state.cart.length, 0);
  assert.equal(state.orders.find(order => order.ma_don_hang === orderId).tinh_trang_don_hang, 'da_xac_nhan');
  const { rows: [stale] } = await db.query('select public.dngo_save_commerce($1,$2,$3,$4) as applied',
    [stateId, randomUUID(), randomUUID(), state]);
  assert.equal(stale.applied, false);
  await assert.rejects(db.query('select public.dngo_save_commerce($1,$2,$3,$4)',
    [stateId, revision, randomUUID(), { ...state, ingredients: [null] }]), /not-null/);

  await stop();
  await start();
  assert.equal(await stock(), initial - 2);
  const detail = await request('/api/orders/' + orderId, { token: buyer });
  assert.equal(detail.data.tinh_trang_don_hang, 'da_xac_nhan');
  assert.equal(detail.data.timeline.at(-1).kind, 'confirmed');
});
