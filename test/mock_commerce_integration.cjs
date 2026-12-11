const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const net = require('node:net');
const os = require('node:os');
const path = require('node:path');
const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { randomUUID } = require('node:crypto');
const test = require('node:test');

async function freePort() {
  const server = net.createServer();
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  const port = server.address().port;
  await new Promise(resolve => server.close(resolve));
  return port;
}

async function fixture(t, storageEnv = { DNGO_STORAGE: 'json' }) {
  const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'dngo-commerce-test-'));
  const state = path.join(directory, 'orders.json');
  const port = await freePort();
  let processHandle;

  async function request(route, { method = 'GET', body, token, status = 200 } = {}) {
    const response = await fetch(`http://127.0.0.1:${port}${route}`, {
      method,
      body: body === undefined ? undefined : JSON.stringify(body),
      headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: 'Bearer ' + token } : {}) },
    });
    const data = await response.json();
    assert.equal(response.status, status, `${method} ${route}: ${data.message || ''}`);
    return data;
  }

  async function stop() {
    if (processHandle?.exitCode === null && processHandle?.signalCode === null) {
      const stopped = once(processHandle, 'exit');
      processHandle.kill();
      await stopped;
    }
  }

  async function start() {
    processHandle = spawn(process.execPath, [path.join(__dirname, '../mock_server.js')], {
      env: { ...process.env, DNGO_HOST: '127.0.0.1', DNGO_PORT: String(port), DNGO_STATE_FILE: state, ...storageEnv },
      stdio: ['ignore', 'ignore', 'pipe'],
    });
    let stderr = '';
    processHandle.stderr.on('data', chunk => { stderr += chunk.toString(); });
    for (let i = 0; i < 50; i++) {
      if (processHandle.exitCode !== null) break;
      try {
        await request('/health');
        return;
      } catch (_) {
        await new Promise(resolve => setTimeout(resolve, 30));
      }
    }
    throw new Error('Không thể chạy mock backend: ' + stderr);
  }

  t.after(async () => {
    await stop();
    await fs.rm(directory, { recursive: true, force: true });
  });
  await start();

  const login = async username => (await request('/api/auth/login', {
    method: 'POST', body: { username, password: 'demo123' },
  })).token;
  const buyer = await login('nguoimua');
  const seller = await login('nguoiban');
  const add = (quantity = 1, status = 200) => request('/api/buyer/cart/items', {
    token: buyer, method: 'POST', status, body: { ingredient_id: 'NL01', stall_id: 'GH01', cart_quantity: quantity },
  });
  const place = async () => (await request('/api/buyer/cart/checkout', { method: 'POST', token: buyer })).order_id;
  const cart = () => request('/api/buyer/cart', { token: buyer });
  const stock = async () => (await request('/api/buyer/nguyen-lieu/NL01')).sellers.data
    .find(offer => offer.ma_gian_hang === 'GH01').so_luong_ban;
  const detail = async id => (await request('/api/orders/' + id, { token: buyer })).data;
  return { request, state, start, stop, login, buyer, seller, add, place, cart, stock, detail };
}

test('Checkout reserves stock and cancellation restores it exactly once after a server restart', async t => {
  const api = await fixture(t);
  const initial = await api.stock();
  await api.add(initial + 1, 409);
  await api.add(2);
  const order = await api.place();
  assert.equal(await api.stock(), initial - 2);
  await api.stop();
  await api.start();
  assert.equal(await api.stock(), initial - 2);
  assert.equal((await api.detail(order)).timeline[0].kind, 'placed');
  await api.request('/api/orders/' + order, { method: 'DELETE', status: 401 });
  const cancel = () => api.request('/api/orders/' + order, {
    method: 'DELETE', token: api.buyer, body: { reason: 'Đổi kế hoạch nấu ăn' },
  });
  await cancel();
  await cancel();
  assert.equal((await api.cart()).items[0].cart_quantity, 2);
  assert.equal(await api.stock(), initial);
  const details = await api.detail(order);
  assert.equal(details.tinh_trang_don_hang, 'da_huy');
  assert.equal(details.can_cancel, false);
  assert.equal(details.timeline.filter(event => event.kind === 'cancelled').length, 1);
  const notifications = await api.request('/api/seller/notifications', { token: api.seller });
  assert.ok(notifications.data.some(item => item.order_id === order && item.note === 'Đổi kế hoạch nấu ăn'));
  await api.stop();
  await api.start();
  assert.equal((await api.cart()).items[0].cart_quantity, 2);
  assert.equal((await api.detail(order)).tinh_trang_don_hang, 'da_huy');
});

test('Seller and shipper transitions, delivery and COD survive a restart', async t => {
  const api = await fixture(t);
  await api.add();
  const id = await api.place();
  await api.request('/api/seller/orders/' + id + '/confirm', { token: api.seller, method: 'POST' });
  await api.request('/api/orders/' + id, { method: 'DELETE', token: api.buyer, status: 409 });
  let shipper = await api.login('shipper');
  const action = (kind, body = {}) => api.request('/api/shipper/orders/' + id + '/' + kind, {
    method: 'POST', token: shipper, body,
  });
  await api.request('/api/shipper/market', { method: 'PUT', token: shipper, body: { id: 'C01' } });
  const notice = await api.request('/api/shipper/notifications', { token: shipper });
  assert.ok(notice.data.some(item => item.order_id === id && item.kind === 'confirmed'));
  await action('accept');
  await action('pickup', { group_id: 'GH01', checked: true });
  await action('start');
  await api.stop();
  await api.start();
  shipper = await api.login('shipper');
  assert.equal((await api.detail(id)).tinh_trang_don_hang, 'dang_giao');
  await action('deliver', { collect_cash: true });
  await api.request('/api/shipper/settlements', {
    method: 'POST', token: shipper, body: { orders: [id], method: 'Tiền mặt' }, status: 201,
  });
  await api.stop();
  await api.start();
  shipper = await api.login('shipper');
  const order = await api.detail(id);
  assert.equal(order.tinh_trang_don_hang, 'da_giao');
  assert.deepEqual(order.timeline.map(item => item.kind), [
    'placed', 'confirmed', 'accepted', 'picked_up', 'shipping', 'delivered',
  ]);
  const state = (await api.request('/api/shipper/workspace', { token: shipper })).data;
  assert.equal(state.assigned.find(job => job.id === id).settled, true);
  assert.equal(state.settlements[0].orders[0], id);
});

test('A failed disk write rolls back checkout, stock and cart', async t => {
  const api = await fixture(t);
  await api.add(2);
  const initial = await api.stock();
  const count = (await api.request('/api/orders', { token: api.buyer })).data.length;
  await fs.rename(api.state, api.state + '.backup');
  await fs.mkdir(api.state);
  await api.request('/api/buyer/cart/checkout', { token: api.buyer, method: 'POST', status: 503 });
  assert.equal((await api.cart()).items[0].cart_quantity, 2);
  assert.equal(await api.stock(), initial);
  assert.equal((await api.request('/api/orders', { token: api.buyer })).data.length, count);
});

test('The expanded catalog supports search, paging, recipe servings and checkout', async t => {
  const api = await fixture(t);
  const dishes = await api.request('/api/buyer/mon-an?limit=12&page=1');
  const next = await api.request('/api/buyer/mon-an?limit=12&page=2');
  const ingredients = await api.request('/api/buyer/nguyen-lieu?limit=12');
  assert.ok(dishes.meta.total >= 180 && dishes.meta.hasNext);
  assert.ok(ingredients.meta.total >= 215 && ingredients.meta.hasNext);
  assert.ok(!next.data.some(dish => dishes.data.some(first => first.ma_mon_an === dish.ma_mon_an)));
  const search = await api.request('/api/buyer/mon-an?search=pho+ga');
  assert.equal(search.data[0].ten_mon_an, 'Phở gà');
  const recipe = (await api.request('/api/buyer/mon-an/MAX-pho-ga?khau_phan=2')).detail;
  assert.equal(recipe.khau_phan_hien_tai, 2);
  const noodles = recipe.nguyen_lieu.find(item => item.ma_nguyen_lieu === 'NLX-pho');
  assert.equal(noodles.so_luong, 360);
  assert.equal(noodles.don_vi_ban, 'Kg');
  const supplier = noodles.gian_hang[0];
  assert.ok(supplier.so_luong_ban > 0);
  await api.request('/api/buyer/cart/items', { token: api.buyer, method: 'POST', body: {
    ingredient_id: 'NLX-pho', stall_id: supplier.ma_gian_hang, cart_quantity: 0.36,
  } });
  const orderId = await api.place();
  const order = await api.detail(orderId);
  assert.equal(order.items[0].so_luong, 0.36);
  assert.equal(order.tong_tien, 12600);
});

test('A previous catalog gets the new inventory without resetting existing stock', async t => {
  const api = await fixture(t);
  await api.add(2);
  await api.place();
  const previousStock = await api.stock();
  await api.stop();

  const state = JSON.parse(await fs.readFile(api.state, 'utf8'));
  delete state.catalogRevision;
  state.ingredients = state.ingredients.filter(item => !item.ma_nguyen_lieu.startsWith('NLX-'));
  for (const [stall, offers] of Object.entries(state.stallIngredients)) {
    state.stallIngredients[stall] = offers.filter(item => !item.ma_nguyen_lieu.startsWith('NLX-'));
  }
  await fs.writeFile(api.state, JSON.stringify(state));
  await api.start();
  assert.equal(await api.stock(), previousStock);
  const search = await api.request('/api/buyer/nguyen-lieu?search=dau+hu+non');
  assert.equal(search.data[0].ma_nguyen_lieu, 'NLX-dau-hu-non');
  const ingredient = await api.request('/api/buyer/nguyen-lieu/NLX-dau-hu-non');
  assert.equal(ingredient.sellers.data.length, 1);
});

test('New recipes and ingredients have local photos, including the supplier offer and cart', async t => {
  const api = await fixture(t);
  async function list(route) {
    const first = await api.request(route + '?limit=100&page=1');
    return [...first.data, ...await Promise.all(
      Array.from({ length: Math.ceil(first.meta.total / 100) - 1 }, (_, i) =>
        api.request(route + '?limit=100&page=' + (i + 2)).then(page => page.data)),
    ).then(pages => pages.flat())];
  }

  const [dishes, ingredients] = await Promise.all([list('/api/buyer/mon-an'), list('/api/buyer/nguyen-lieu')]);
  const recipePhotos = new Set(dishes.map(item => item.hinh_anh));
  assert.equal(recipePhotos.size, dishes.length, 'Each recipe has its own photo');
  assert.ok([...recipePhotos].every(source => !source.includes('/group-')));
  const ingredientPhotos = new Set(ingredients.map(item => item.hinh_anh));
  assert.equal(ingredientPhotos.size, ingredients.length, 'Each ingredient has its own photo');
  assert.ok([...ingredientPhotos].every(source => !source.includes('/group-')));
  const urls = new Set([...recipePhotos, ...ingredientPhotos]);
  assert.ok(urls.size > 80);
  for (const source of urls) {
    const local = new URL(source);
    assert.ok(local.pathname.startsWith('/demo-images/'));
    local.hostname = '127.0.0.1';
    const response = await fetch(local);
    assert.equal(response.status, 200, source);
    assert.match(response.headers.get('content-type'), /^image\//, source);
    assert.ok((await response.arrayBuffer()).byteLength > 100);
  }

  const recipe = (await api.request('/api/buyer/mon-an/MAX-pho-ga')).detail;
  assert.match(recipe.hinh_anh, /food-01\.jpg$/);
  const noodles = recipe.nguyen_lieu.find(item => item.ma_nguyen_lieu === 'NLX-pho');
  assert.match(noodles.hinh_anh, /pantry-02\.jpg$/);
  const supplier = noodles.gian_hang[0];
  assert.equal(supplier.hinh_anh, noodles.hinh_anh);
  await api.request('/api/buyer/cart/items', {
    token: api.buyer, method: 'POST', body: {
      ingredient_id: 'NLX-pho', stall_id: supplier.ma_gian_hang, cart_quantity: 1,
    },
  });
  assert.equal((await api.cart()).items[0].hinh_anh, noodles.hinh_anh);

  const tofu = await api.request('/api/buyer/nguyen-lieu/NLX-dau-hu-non');
  const tofuPhoto = tofu.detail.hinh_anh_moi_nhat;
  assert.match(tofuPhoto, /grocery-dau-hu-non\.jpg$/);
  await api.request('/api/buyer/cart/items', {
    token: api.buyer, method: 'POST', body: {
      ingredient_id: 'NLX-dau-hu-non', stall_id: tofu.sellers.data[0].ma_gian_hang, cart_quantity: 1,
    },
  });

  await api.stop();
  const previousState = JSON.parse(await fs.readFile(api.state, 'utf8'));
  previousState.catalogRevision = 3;
  const tofuGroupPhoto = new URL('group-10.jpg', tofuPhoto).href;
  previousState.ingredients.find(item => item.ma_nguyen_lieu === 'NLX-dau-hu-non').hinh_anh = tofuGroupPhoto;
  previousState.stallIngredients[tofu.sellers.data[0].ma_gian_hang]
    .find(item => item.ma_nguyen_lieu === 'NLX-dau-hu-non').hinh_anh = tofuGroupPhoto;
  previousState.cart.find(item => item.ingredient_id === 'NLX-dau-hu-non').hinh_anh = tofuGroupPhoto;
  const customImage = 'https://example.invalid/seller-photo.jpg';
  previousState.ingredients.find(item => item.ma_nguyen_lieu === 'NLX-pho').hinh_anh = customImage;
  await fs.writeFile(api.state, JSON.stringify(previousState));
  await api.start();
  const restoredCart = await api.cart();
  assert.equal(restoredCart.items.find(item => item.ingredient_id === 'NLX-dau-hu-non').hinh_anh, tofuPhoto);
  const restored = await api.request('/api/buyer/nguyen-lieu/NLX-dau-hu-non');
  assert.equal(restored.detail.hinh_anh_moi_nhat, tofuPhoto);
  assert.equal(restored.sellers.data[0].hinh_anh, tofuPhoto);
  const custom = await api.request('/api/buyer/nguyen-lieu/NLX-pho');
  assert.equal(custom.detail.hinh_anh_moi_nhat, customImage);
});

test('Recipe details return cooking steps and measured ingredients for the selected dish and servings', async t => {
  const api = await fixture(t);
  const detail = async (id, servings) => (await api.request(
    '/api/buyer/mon-an/' + id + (servings ? '?khau_phan=' + servings : ''),
  )).detail;
  const measure = (recipe, id) => recipe.nguyen_lieu.find(item => item.ma_nguyen_lieu === id);
  const classics = Array.from({ length: 19 }, (_, i) => 'MA' + String(i + 1).padStart(2, '0'));
  const expanded = require('../mock_recipes').recipes.map(recipe => recipe.id);
  for (const id of [...classics, ...expanded]) {
    const recipe = await detail(id);
    assert.ok(recipe.cach_thuc_hien.length > 25, id);
    if (classics.includes(id)) assert.ok(recipe.so_che && recipe.cach_dung, id);
    const references = recipe.nguyen_lieu.map(item => item.ma_nguyen_lieu ?? item.ten_nguyen_lieu);
    assert.equal(new Set(references).size, references.length, id);
    for (const item of recipe.nguyen_lieu) {
      assert.ok(item.so_luong > 0 && item.don_vi_goc && item.ten_nguyen_lieu, id);
      if (item.ma_nguyen_lieu) {
        assert.ok(item.hinh_anh && item.don_vi_ban && item.gian_hang.length > 0, item.ma_nguyen_lieu);
      } else {
        assert.deepEqual(item.gian_hang, [], item.ten_nguyen_lieu);
      }
    }
  }

  const [bun, bunForTwo, com, canh, ca, goi, bunDau] = await Promise.all([
    detail('MA06'), detail('MA06', 2), detail('MA01'), detail('MA03'),
    detail('MA05'), detail('MA18'), detail('MAX-bun-dau-mam-tom'),
  ]);
  assert.equal(bun.khau_phan_hien_tai, 4);
  assert.equal(bunForTwo.khau_phan_hien_tai, 2);
  assert.equal(measure(bun, 'NLX-bun').so_luong, 800);
  assert.equal(measure(bunForTwo, 'NLX-bun').so_luong, 400);
  assert.equal(measure(bunForTwo, 'NLX-mam-ruoc').dinh_luong, '17.5');
  assert.equal(measure(bunForTwo, 'NLX-mam-ruoc').don_vi_goc, 'g');
  assert.equal(measure(bunForTwo, 'NLX-mam-ruoc').don_vi_ban, 'Hũ');
  assert.equal(bunForTwo.nguyen_lieu.find(item => item.ten_nguyen_lieu === 'Nước lọc').so_luong, 1250);
  assert.ok(['NLX-xuong-bo', 'NLX-bo-bap', 'NLX-heo-chan', 'NLX-sa'].every(id => measure(bun, id)));
  assert.ok(measure(com, 'NLX-heo-suon') && !measure(com, 'NL01'));
  assert.ok(com.nguyen_lieu.some(item => item.ten_nguyen_lieu === 'Bì heo'));
  assert.ok(measure(canh, 'NLX-ca-loc') && measure(canh, 'NLX-me'));
  assert.ok(measure(ca, 'NLX-cam') && !measure(ca, 'NL07'));
  assert.ok(measure(goi, 'NLX-xoai-xanh') && measure(goi, 'NLX-heo-bung'));
  assert.ok(measure(bunDau, 'NLX-tac') && measure(bunDau, 'NLX-duong'));
});


test('Firestore preserves checkout and seller confirmation across restarts', {
  skip: !process.env.FIRESTORE_EMULATOR_HOST && 'Requires the Firestore emulator',
}, async t => {
  const projectId = process.env.FIREBASE_PROJECT_ID || 'demo-dngo';
  const id = 'checkout-' + randomUUID();
  const api = await fixture(t, {
    DNGO_STORAGE: 'firebase',
    FIREBASE_PROJECT_ID: projectId,
    DNGO_FIREBASE_STATE_ID: id,
  });
  assert.equal((await api.request('/health')).storage, 'firebase');
  const { createFirebaseStore } = require('../mock_firebase_store');
  const first = createFirebaseStore({ projectId, id });
  const stale = createFirebaseStore({ projectId, id });
  t.after(() => Promise.all([first.close(), stale.close()]));
  const initialState = await first.load();
  assert.ok(initialState.ingredients.some(item => item.ma_nguyen_lieu === 'NL01'));
  assert.equal(initialState.cart.length, 0);
  const initialStock = await api.stock();
  await Promise.all([api.add(1), api.add(1)]);
  const order = await api.place();
  assert.equal(await api.stock(), initialStock - 2);
  assert.equal((await api.cart()).items.length, 0);
  await api.request('/api/seller/orders/' + order + '/confirm', { method: 'POST', token: api.seller });
  await api.stop();

  const snapshot = await first.load();
  await stale.load();
  const stored = snapshot.orders.find(item => item.ma_don_hang === order);
  assert.ok(stored.timeline.some(item => item.kind === 'confirmed'));
  await first.save(snapshot);
  await assert.rejects(stale.save(snapshot), /trạng thái Firestore/i);

  const dbUrl = 'http://' + process.env.FIRESTORE_EMULATOR_HOST +
    '/v1/projects/' + projectId + '/databases/(default)/documents/dngo_commerce/' + id;
  assert.equal((await fetch(dbUrl)).status, 403, 'Direct clients must not read commerce data');

  await api.start();
  assert.equal(await api.stock(), initialStock - 2);
  assert.equal((await api.detail(order)).tinh_trang_don_hang, 'da_xac_nhan');
});

test('Firebase email accounts retain their profiles and keep carts, orders and stalls separate', {
  skip: !(process.env.FIREBASE_AUTH_EMULATOR_HOST && process.env.FIRESTORE_EMULATOR_HOST)
    && 'Requires the Firebase Auth and Firestore emulators',
}, async t => {
  const environment = {
    DNGO_AUTH: 'firebase',
    DNGO_ENABLE_DEMO_AUTH: '1',
    DNGO_STORAGE: 'firebase',
    DNGO_FIREBASE_STATE_ID: 'auth-' + randomUUID(),
    FIREBASE_PROJECT_ID: process.env.FIREBASE_PROJECT_ID || 'demo-dngo',
  };
  const api = await fixture(t, environment);
  const makeAccount = (role = 'nguoi_mua') => ({
    username: randomUUID() + '@example.com',
    password: randomUUID(),
    ten_nguoi_dung: 'Tài khoản kiểm thử',
    role,
  });
  const register = (body, status = 201) => api.request('/api/auth/register', { method: 'POST', body, status });
  const login = (body, status = 200) => api.request('/api/auth/login', { method: 'POST', body, status });
  const first = makeAccount();
  const buyer = await register(first);
  const secondDevice = await fixture(t, environment);
  const secondSession = await secondDevice.request('/api/auth/login', { method: 'POST', body: first });
  assert.equal(secondSession.data.user_id, buyer.data.user_id);
  const otherBuyer = await register(makeAccount());
  const seller = await register(makeAccount('nguoi_ban'));

  await register(first, 409);
  await register(makeAccount('admin'), 400);
  await login({ ...first, password: 'incorrect' }, 401);
  await login({ username: 'nguoiban', password: 'incorrect' }, 401);
  assert.equal((await login({ ...first, role: 'nguoi_ban' })).data.buyer_id, buyer.data.user_id);
  const refreshed = await api.request('/api/auth/refresh', {
    method: 'POST', body: { refresh_token: buyer.refresh_token },
  });
  assert.equal((await api.request('/api/auth/me', { token: refreshed.token })).data.role, 'nguoi_mua');
  await api.request('/api/auth/me', { status: 401 });
  await api.request('/api/buyer/cart', { status: 401, token: 'dngo_local_bmd1b2ltdWE=_123' });
  await api.request('/api/seller/products', { status: 403, token: buyer.token });

  const product = (await api.request('/api/seller/products', {
    method: 'POST', status: 201, token: seller.token,
    body: { ma_nguyen_lieu: 'NL01', gia_goc: 50000, so_luong_ban: 3 },
  })).data;
  assert.equal(product.ma_gian_hang, seller.data.stall_id);
  await api.request('/api/buyer/cart/items', {
    method: 'POST', token: buyer.token,
    body: { ingredient_id: product.ma_nguyen_lieu, stall_id: product.ma_gian_hang, cart_quantity: 1 },
  });
  const cart = token => api.request('/api/buyer/cart', { token });
  const [item] = (await cart(buyer.token)).items;
  const remoteCart = await secondDevice.request('/api/buyer/cart', { token: secondSession.token });
  assert.equal(remoteCart.items[0].cart_item_id, item.cart_item_id);
  assert.equal((await cart(otherBuyer.token)).items.length, 0);
  await api.request('/api/buyer/cart/' + item.cart_item_id, {
    method: 'DELETE', status: 404, token: otherBuyer.token,
  });
  const { order_id: orderId } = await api.request('/api/buyer/cart/checkout', { method: 'POST', token: buyer.token });
  await api.request('/api/orders/' + orderId, { status: 404, token: otherBuyer.token });
  await api.request('/api/seller/orders/' + orderId, { status: 404, token: api.seller });
  await api.request('/api/seller/orders/' + orderId + '/confirm', { method: 'POST', token: seller.token });
  const remoteOrder = await secondDevice.request('/api/orders/' + orderId, { token: secondSession.token });
  assert.equal(remoteOrder.data.tinh_trang_don_hang, 'da_xac_nhan');
  assert.equal((await secondDevice.request('/api/buyer/cart', { token: secondSession.token })).items.length, 0);

  await api.stop();
  await api.start();
  const order = (await api.request('/api/orders/' + orderId, { token: buyer.token })).data;
  assert.equal(order.tinh_trang_don_hang, 'da_xac_nhan');
  assert.equal((await api.request('/api/seller/stall', { token: seller.token })).data.id, seller.data.stall_id);
  const profileUrl = `http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/projects/${process.env.FIREBASE_PROJECT_ID || 'demo-dngo'}/databases/(default)/documents/dngo_users/${buyer.data.user_id}`;
  assert.equal((await fetch(profileUrl, { headers: { Authorization: 'Bearer ' + buyer.token } })).status, 403);
});

test('Market ledger, driver assignments and COD sync across two Firebase backend instances', {
  skip: !(process.env.FIREBASE_AUTH_EMULATOR_HOST && process.env.FIRESTORE_EMULATOR_HOST),
}, async t => {
  const projectId = process.env.FIREBASE_PROJECT_ID || 'demo-dngo';
  const environment = { DNGO_AUTH: 'firebase', DNGO_ENABLE_DEMO_AUTH: '1', DNGO_STORAGE: 'firebase',
    FIREBASE_PROJECT_ID: projectId, DNGO_FIREBASE_STATE_ID: 'roles-' + randomUUID() };
  const first = await fixture(t, environment);
  const second = await fixture(t, environment);
  const { initializeApp, deleteApp } = require('firebase-admin/app');
  const { getFirestore } = require('firebase-admin/firestore');
  const app = initializeApp({ projectId }, 'roles-' + randomUUID());
  t.after(() => deleteApp(app));
  const db = getFirestore(app);
  async function provision(role) {
    const account = { username: randomUUID() + '@example.com', password: randomUUID(), ten_nguoi_dung: role };
    const { data, token } = await first.request('/api/auth/register', { method: 'POST', body: account, status: 201 });
    await first.request('/api/market-manager/market', { token, status: 403 });
    await first.request('/api/shipper/workspace', { token, status: 403 });
    await db.collection('dngo_users').doc(data.user_id).update({ role, vai_tro: role, ma_cho: 'C01' });
    const login = async api => (await api.request('/api/auth/login', { method: 'POST', body: account })).token;
    return [await login(first), await login(second)];
  }
  const [manager, managerTwo] = await provision('quan_ly_cho');
  const [driver, driverTwo] = await provision('shipper');
  const [other] = await provision('shipper');
  await first.request('/api/market-manager/market', { token: driver, status: 403 });
  await first.request('/api/shipper/workspace', { token: manager, status: 403 });
  const merchant = (await first.request('/api/market-manager/sellers', {
    token: manager, method: 'POST', status: 201, body: { ten_nguoi_dung: 'Chủ sạp', sdt: '0901234567',
      dia_chi: 'Chợ Bến Thành', stall_code: 'T-01' },
  })).data;
  await first.request('/api/market-manager/stalls/' + merchant.id, { token: manager, method: 'PUT',
    body: { status: 'tam_nghi', note: 'Nghỉ hôm nay' } });
  const map = (await second.request('/api/market-manager/map', { token: managerTwo })).data;
  assert.equal(map.stores.find(s => s.id === merchant.id).tinh_trang, 'tam_nghi');
  assert.equal(map.journal[0].note, 'Nghỉ hôm nay');
  const tax = { stall_id: merchant.id, month: '2026-12', amount: 500000, method: 'Tiền mặt' };
  const receipt = (await second.request('/api/market-manager/taxes', { method: 'POST', token: managerTwo,
    body: tax, status: 201 })).data;
  assert.equal((await first.request('/api/market-manager/taxes/history', { token: manager })).data[0].id, receipt.id);
  await first.request('/api/market-manager/taxes', { method: 'POST', token: manager, body: tax, status: 409 });
  for (const token of [driver, other]) await first.request('/api/shipper/market', {
    method: 'PUT', token, body: { id: 'C01' },
  });
  const workspace = async token => (await second.request('/api/shipper/workspace', { token })).data;
  assert.equal((await workspace(driverTwo)).stalls.find(s => s.id === merchant.id).open, false);
  await first.add();
  const id = await first.place();
  await first.request('/api/seller/orders/' + id + '/confirm', { token: first.seller, method: 'POST' });
  const action = (api, token, step, body, status = 200) => api.request('/api/shipper/orders/' + id + '/' + step,
    { method: 'POST', token, status, body });
  await action(first, driver, 'accept');
  await action(second, other, 'accept', {}, 409);
  assert.ok(!(await workspace(other)).assigned.some(job => job.id === id));
  await action(second, other, 'report', { note: 'Test' }, 409);
  await action(second, driverTwo, 'pickup', { group_id: 'GH01', checked: true });
  await action(first, driver, 'start');
  await action(second, driverTwo, 'deliver', { collect_cash: true });
  const settlement = { orders: [id], method: 'Tiền mặt' };
  await first.request('/api/shipper/settlements', { method: 'POST', token: other, body: settlement, status: 409 });
  await first.request('/api/shipper/settlements', { method: 'POST', token: driver, body: settlement, status: 201 });
  await second.stop();
  await second.start();
  assert.equal((await workspace(driverTwo)).assigned.find(job => job.id === id).settled, true);
  assert.equal((await workspace(other)).settlements.length, 0);
  assert.equal((await first.detail(id)).tinh_trang_don_hang, 'da_giao');
});
