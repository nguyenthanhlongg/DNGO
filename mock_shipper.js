const { randomUUID, scryptSync, timingSafeEqual } = require('node:crypto');
const { event, ensureHistory, activityFor } = require('./mock_order_activity');

function createShipper({ orders, stalls, market, ingredients, sendJson }) {
  const prefix = '/api/shipper/';
  const primary = { ...market, hours: '06:00–19:00', distance: 1.2 };
  const markets = [
    primary,
    { ma_cho: 'DN01', ten_cho: 'Chợ Bắc Mỹ An', dia_chi: 'Ngũ Hành Sơn, Đà Nẵng', hours: '06:00–18:00', distance: 2.3 },
    { ma_cho: 'DN02', ten_cho: 'Chợ Hàn', dia_chi: 'Hải Châu, Đà Nẵng', hours: '06:00–19:00', distance: 2.8 },
    { ma_cho: 'DN03', ten_cho: 'Chợ Cồn', dia_chi: 'Thanh Khê, Đà Nẵng', hours: '06:00–17:00', distance: 3.5 },
  ];
  const demoProfile = {
    user_id: 'SHIP_01', ma_nguoi_dung: 'SHIP_01', role: 'shipper', vai_tro: 'shipper',
    ten_dang_nhap: 'shipper', ten_nguoi_dung: 'Phạm Vĩnh Tường', user_name: 'Phạm Vĩnh Tường',
    phone: '0907654321', email: 'shipper@dngo.example', address: '',
    ready: true, market_id: '', bank: '', bank_branch: '', bank_last4: '', bank_holder: '',
  };
  const sessions = new Map();
  const deliveries = new Map();
  const settlements = [];
  const salt = randomUUID();
  const hash = value => scryptSync(value, salt, 64);
  let password = hash('demo123');
  const valid = value => typeof value === 'string' && value.length <= 256 && timingSafeEqual(password, hash(value));
  const session = req => sessions.get((req.headers.authorization || '').replace(/^Bearer /, ''));
  const now = () => new Date().toISOString();
  const orderId = order => order.ma_don_hang || order.order_id;
  const orderStatus = order => order.order_status || order.tinh_trang_don_hang;
  const orderMarket = order => order.ma_cho || primary.ma_cho;
  const time = order => order.ngay_tao;
  const isCash = order => ['tien_mat', 'cod'].includes(order.thanh_toan?.hinh_thuc);
  const demoFee = 15000;

  function signIn(req, res, body) {
    if (!valid(body.mat_khau || body.password)) return sendJson(res, 401, { message: 'Sai tên đăng nhập hoặc mật khẩu.' });
    const token = 'dngo_shipper_' + randomUUID();
    sessions.set(token, { id: randomUUID(), device: req.headers['user-agent'] || 'Trình duyệt', time: now(), active: true });
    return sendJson(res, 200, { token, data: demoProfile });
  }

  function seedDemo() {
    if (orders.some(order => orderId(order) === 'DH-SHIP-DEMO')) return;
    const items = ingredients.slice(0, 4).filter((_, index) => index === 0 || index === 3).map(item => ({
      ma_nguyen_lieu: item.ma_nguyen_lieu, ma_gian_hang: item.ma_gian_hang, ten_nguyen_lieu: item.ten_nguyen_lieu,
      don_vi: item.don_vi, so_luong: 1, thanh_tien: item.gia_goc, don_gia: item.gia_goc, gia_cuoi: item.gia_goc,
    }));
    const total = items.reduce((sum, item) => sum + item.thanh_tien, 0);
    const address = JSON.stringify({ name: 'Nguyễn Văn Khách Demo', phone: '', address: 'Đường Lê Lợi, Quận 1, TP.HCM' });
    orders.push({
      ma_don_hang: 'DH-SHIP-DEMO', order_id: 'DH-SHIP-DEMO', ma_cho: primary.ma_cho, ngay_tao: now(),
      order_status: 'da_xac_nhan', tinh_trang_don_hang: 'da_xac_nhan', tong_tien: total, total_price: total,
      nguyen_lieu: items, chi_tiet_don_hang: items,
      dia_chi_giao_hang: address, delivery_address: address,
      nguoi_mua: { ten_nguoi_dung: 'Nguyễn Văn Khách Demo' },
      thanh_toan: { hinh_thuc: 'tien_mat', hinh_thuc_text: 'Tiền mặt khi nhận hàng (COD)', da_thanh_toan: false },
    });
  }

  function pickupGroups(order) {
    const groups = new Map();
    for (const item of order.chi_tiet_don_hang || order.nguyen_lieu || []) {
      const ingredient = ingredients.find(entry => entry.ma_nguyen_lieu === item.ma_nguyen_lieu);
      const stallId = item.ma_gian_hang || item.stall_id || ingredient?.ma_gian_hang || 'unknown';
      const stall = stalls.find(entry => entry.ma_gian_hang === stallId);
      if (!groups.has(stallId)) groups.set(stallId, {
        id: stallId, name: stall?.ten_gian_hang || 'Gian hàng trong đơn', location: stall?.vi_tri || '', items: [],
      });
      groups.get(stallId).items.push({
        name: item.ten_nguyen_lieu || item.ingredient_name || ingredient?.ten_nguyen_lieu || 'Nguyên liệu',
        quantity: item.so_luong || item.quantity || 1, unit: item.don_vi || ingredient?.don_vi || '',
      });
    }
    return [...groups.values()];
  }

  function orderView(order, delivery) {
    let recipient = {};
    if (delivery) {
      const raw = order.delivery_address || order.dia_chi_giao_hang;
      try { recipient = typeof raw === 'string' ? JSON.parse(raw) || {} : raw || {}; } catch (_) { recipient = { address: raw }; }
    }
    return {
      id: orderId(order), market_id: orderMarket(order), created_at: time(order),
      amount: order.tong_tien || order.total_price || 0, cod: isCash(order) && (!order.thanh_toan?.da_thanh_toan || delivery?.cod > 0),
      groups: pickupGroups(order), state: delivery?.state || 'available',
      picked: delivery?.picked || [], fee: demoFee, recipient,
      delivered_at: delivery?.deliveredAt, cash: delivery?.cod || 0,
      settled: Boolean(delivery?.settled), note: delivery?.note || '',
      proof: Boolean(delivery?.proof), timeline: ensureHistory(order),
    };
  }

  async function handle(req, res, pathname, query, body, auth) {
    const endpoint = pathname.slice(prefix.length);
    const ok = (data, status = 200) => sendJson(res, status, { success: true, data });
    const fail = (status, message) => sendJson(res, status, { success: false, message });
    const current = session(req);
    const cloud = req.firebaseProfile;
    if (cloud ? cloud.role !== 'shipper' : !current?.active) return fail(401, 'Vui lòng đăng nhập lại bằng tài khoản shipper.');
    const profile = cloud ? { ready: true, market_id: '', ...cloud } : demoProfile;
    const owner = delivery => delivery && (delivery.shipperId || 'SHIP_01') === profile.user_id;
    const updateProfile = async fields => {
      if (cloud) await auth.updateProfile(cloud, fields);
      return ok(Object.assign(profile, fields));
    };
    const method = req.method;
    const field = key => typeof body[key] === 'string' ? body[key].trim() : '';

    if (endpoint === 'workspace' && method === 'GET') {
      const available = orders.filter(order =>
        orderMarket(order) === profile.market_id && orderStatus(order) === 'da_xac_nhan' && !order.ma_shipper && !deliveries.has(orderId(order)),
      ).map(order => orderView(order));
      const assigned = orders.filter(order => owner(deliveries.get(orderId(order))))
        .map(order => orderView(order, deliveries.get(orderId(order))));
      const marketStalls = stalls.filter(stall => stall.ma_cho === profile.market_id).map(stall => ({
        id: stall.ma_gian_hang, name: stall.ten_gian_hang, code: stall.stall_code || stall.vi_tri,
        location: stall.vi_tri, open: stall.tinh_trang === 'dang_mo_cua',
      }));
      return ok({ profile, markets, available, assigned, stalls: marketStalls, settlements: settlements.filter(owner) });
    }
    if (endpoint === 'notifications' && method === 'GET') {
      return ok(activityFor(orders, 'shipper', { shipperId: profile.user_id, marketId: profile.market_id }));
    }
    if (endpoint === 'market' && method === 'PUT') {
      const id = field('id');
      if (!markets.some(item => item.ma_cho === id)) return fail(404, 'Không tìm thấy chợ.');
      return updateProfile({ market_id: id });
    }
    if (endpoint === 'profile' && method === 'PUT') {
      if (typeof body.ready === 'boolean') return updateProfile({ ready: body.ready });
      const name = field('name');
      const phone = field('phone');
      const email = field('email');
      if (!name || !/^\+?\d{8,15}$/.test(phone) || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        return fail(400, 'Vui lòng nhập tên, email và số điện thoại hợp lệ.');
      }
      if (cloud && email !== cloud.email) return fail(400, 'Vui lòng giữ email đăng nhập Firebase hiện tại.');
      return updateProfile({ ten_nguoi_dung: name, user_name: name, phone, sdt: phone, email, address: field('address'), dia_chi: field('address') });
    }
    if (endpoint === 'bank' && method === 'PUT') {
      const bank = field('bank');
      const holder = field('holder');
      const last4 = field('last4');
      if (!bank || !holder || !/^\d{4}$/.test(last4)) return fail(400, 'Nhập tên ngân hàng, chủ tài khoản và bốn số cuối.');
      return updateProfile({ bank, bank_holder: holder, bank_last4: last4, bank_branch: field('branch') });
    }
    if (endpoint === 'password' && method === 'PUT') {
      if (!valid(body.current_password)) return fail(400, 'Mật khẩu hiện tại không chính xác.');
      const value = body.new_password;
      if (typeof value !== 'string' || value.length < 8 || value.length > 256 ||
        !/[a-z]/.test(value) || !/[A-Z]/.test(value) || !/\d/.test(value) || !/[^A-Za-z0-9\s]/.test(value)) {
        return fail(400, 'Mật khẩu phải có ít nhất 8 ký tự, chữ hoa, chữ thường, số và ký tự đặc biệt.');
      }
      password = hash(value);
      return ok(null);
    }
    if (endpoint === 'sessions' && method === 'GET') {
      return ok([...sessions.values()].reverse().map(item => ({ ...item, current: current === item })));
    }
    if (endpoint === 'sessions/current' && method === 'DELETE') { current.active = false; return ok(null); }
    if (endpoint === 'settlements' && method === 'POST') {
      const ids = [...new Set(Array.isArray(body.orders) ? body.orders : [])];
      const selected = ids.map(id => deliveries.get(id));
      if (!ids.length || selected.some(item => !owner(item) || item.state !== 'delivered' || !item.cod || item.settled)) {
        return fail(409, 'Danh sách COD đã thay đổi hoặc không có đơn đủ điều kiện.');
      }
      const payment = field('method');
      if (!['Tiền mặt', 'Chuyển khoản mô phỏng', 'Ví mô phỏng'].includes(payment)) return fail(400, 'Chọn phương thức nộp tiền.');
      const amount = selected.reduce((sum, item) => sum + item.cod, 0);
      const item = { id: randomUUID(), shipperId: profile.user_id, time: now(), orders: ids, amount, method: payment };
      for (const delivery of selected) delivery.settled = item.id;
      settlements.unshift(item);
      return ok(item, 201);
    }

    const match = endpoint.match(/^orders\/([\w-]+)\/(accept|pickup|start|deliver|report)$/);
    if (!match || method !== 'POST') return fail(404, 'Không tìm thấy chức năng.');
    const [, id, action] = match;
    const order = orders.find(item => orderId(item) === id);
    if (!order) return fail(404, 'Không tìm thấy đơn hàng.');
    let delivery = deliveries.get(id);
    if (action === 'accept') {
      if (delivery || order.ma_shipper || !profile.ready || orderStatus(order) !== 'da_xac_nhan' || orderMarket(order) !== profile.market_id) {
        return fail(409, 'Đơn hàng hiện không thể nhận. Vui lòng kiểm tra trạng thái và chợ đã chọn.');
      }
      delivery = { shipperId: profile.user_id, state: 'picking', picked: [], cod: 0, acceptedAt: now() };
      deliveries.set(id, delivery);
      order.ma_shipper = profile.user_id;
      ensureHistory(order);
      event(order, 'accepted', 'shipper');
      return ok(orderView(order, delivery));
    }
    if (!owner(delivery) || ['da_huy', 'tu_choi'].includes(orderStatus(order))) return fail(409, 'Đơn hàng không còn được giao cho bạn.');
    if (action === 'report') {
      if (!field('note') || field('note').length > 400) return fail(400, 'Nhập mô tả vấn đề tối đa 400 ký tự.');
      delivery.note = field('note');
      ensureHistory(order);
      event(order, 'delivery_failed', 'shipper', { note: delivery.note });
    } else if (action === 'pickup' && delivery.state === 'picking') {
      const group = field('group_id');
      if (!pickupGroups(order).some(item => item.id === group)) return fail(404, 'Không tìm thấy gian hàng của đơn.');
      if (body.checked === true && !delivery.picked.includes(group)) {
        delivery.picked.push(group);
        ensureHistory(order);
        event(order, 'picked_up', 'shipper', { note: pickupGroups(order).find(item => item.id === group)?.name });
      }
      if (body.checked === false) delivery.picked = delivery.picked.filter(item => item !== group);
    } else if (action === 'start' && delivery.state === 'picking') {
      if (!pickupGroups(order).every(item => delivery.picked.includes(item.id))) return fail(409, 'Cần xác nhận lấy đủ hàng trước khi giao.');
      delivery.state = 'traveling';
      ensureHistory(order);
      event(order, 'shipping', 'shipper', { status: 'dang_giao' });
    } else if (action === 'deliver' && delivery.state === 'traveling') {
      const proof = field('proof');
      if (proof && (proof.length > 300000 || !/^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+/=]+$/.test(proof))) {
        return fail(400, 'Ảnh minh chứng không hợp lệ hoặc quá lớn.');
      }
      if (isCash(order) && !order.thanh_toan?.da_thanh_toan) {
        if (body.collect_cash !== true) return fail(400, 'Xác nhận đã nhận tiền COD từ khách.');
        delivery.cod = order.tong_tien || order.total_price || 0;
        order.thanh_toan.da_thanh_toan = true;
      }
      delivery.proof = proof || null;
      delivery.state = 'delivered';
      delivery.deliveredAt = now();
      order.ngay_giao = delivery.deliveredAt;
      ensureHistory(order);
      event(order, 'delivered', 'shipper', { status: 'da_giao', time: delivery.deliveredAt });
    } else {
      return fail(409, 'Thao tác không phù hợp với trạng thái đơn hàng.');
    }
    return ok(orderView(order, delivery));
  }

  function commerceSnapshot() {
    return { deliveries: [...deliveries], settlements, marketId: demoProfile.market_id };
  }
  function restoreCommerce(data) {
    deliveries.clear();
    for (const [id, delivery] of data?.deliveries || []) deliveries.set(id, delivery);
    settlements.splice(0, settlements.length, ...(data?.settlements || []));
    demoProfile.market_id = data?.marketId || '';
  }

  return { prefix, profile: demoProfile, session, signIn, handle, seedDemo, commerceSnapshot, restoreCommerce };
}

module.exports = { createShipper };
