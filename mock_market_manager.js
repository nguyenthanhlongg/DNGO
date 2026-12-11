const { randomUUID, scryptSync, timingSafeEqual } = require('node:crypto');

function createMarketManager({ market, stalls, sellers, orders, users, sendJson, paginate, setStallStatus }) {
  const productTypes = ['Thịt tươi sống', 'Rau củ quả', 'Hải sản tươi sống', 'Trái cây', 'Gia vị & Đồ khô', 'Khác'];
  const journal = [];
  const receipts = [];
  const sessions = new Map();
  const passwordSalt = randomUUID();
  const passwordHash = value => scryptSync(value, passwordSalt, 64);
  let password = passwordHash('demo123');
  const localDate = date => new Intl.DateTimeFormat('sv-SE', { timeZone: 'Asia/Ho_Chi_Minh' }).format(date);
  const monthNow = () => localDate(new Date()).slice(0, 7);
  const bearer = req => (req.headers.authorization || '').replace(/^Bearer /, '');
  const currentSession = req => sessions.get(bearer(req));
  const isAdmin = req => Boolean(currentSession(req));
  const grid = { rows: 3, columns: 3, cell_width: 100, cell_height: 100 };

  const newSession = req => {
    const token = 'dngo_manager_' + randomUUID();
    sessions.set(token, {
      id: randomUUID(),
      device: (req.headers['user-agent'] || 'Trình duyệt').slice(0, 240),
      time: new Date().toISOString(),
      revoked: false,
    });
    return token;
  };
  const validPassword = value => typeof value === 'string' && value.length <= 256 &&
    timingSafeEqual(passwordHash(value), password);

  for (const [index, stall] of stalls.entries()) {
    Object.assign(stall, {
      stall_code: ['A-12', 'B-05', 'C-01'][index],
      category: productTypes[index],
      monthly_tax: 500000,
      grid_row: index,
      grid_col: index,
      grid_floor: 1,
    });
  }
  const initialReceipt = {
    id: 'HD-DEMO-001', month: monthNow(), amount: stalls[1].monthly_tax,
    stall: { ...stalls[1], owner: sellers[1].ten_nguoi_dung },
    method: 'Tiền mặt', note: '', time: new Date().toISOString(),
    collector: users.admin.ten_nguoi_dung, market_name: market.ten_cho,
  };
  if (process.env.DNGO_AUTH !== 'firebase') receipts.push(initialReceipt);

  const open = stall => stall.tinh_trang === 'dang_mo_cua';
  const stallWithOwner = stall => {
    const owner = sellers.find(seller => seller.ma_gian_hang === stall.ma_gian_hang);
    return {
      ...stall,
      owner: owner?.ten_nguoi_dung || stall.ten_gian_hang,
      ...(owner ? { nguoi_dung: { ...owner, ma_nguoi_dung: owner.ma_nguoi_ban, sdt: owner.so_dien_thoai } } : {}),
    };
  };
  const dashboard = manager => {
    const month = monthNow();
    const paid = receipts.filter(item => item.month === month);
    return {
      ...market,
      manager_name: manager.ten_nguoi_dung,
      open_count: stalls.filter(open).length,
      order_count: orders.filter(item => {
        const date = new Date(item.ngay_tao?.replace(' ', 'T') + (item.ngay_tao?.includes('T') ? '' : 'Z'));
        return !Number.isNaN(date.valueOf()) && localDate(date) === localDate(new Date());
      }).length,
      seller_count: stalls.length,
      stall_count: stalls.length,
      pending_count: stalls.length - paid.length,
      tax_total: paid.reduce((sum, item) => sum + item.amount, 0),
      current_month: month,
      categories: productTypes,
    };
  };

  async function handle(req, res, pathname, query, body, auth) {
    const prefix = '/api/market-manager';
    if (!pathname.startsWith(prefix + '/')) return false;
    const endpoint = pathname.slice(prefix.length);
    const ok = data => sendJson(res, 200, { success: true, data });
    const error = (status, message) => sendJson(res, status, { success: false, message });
    const cloud = req.firebaseProfile;
    const manager = cloud || users.admin;
    if (cloud ? cloud.role !== 'quan_ly_cho' || cloud.ma_cho !== market.ma_cho : !currentSession(req) || currentSession(req).revoked) {
      return error(401, 'Vui lòng đăng nhập lại bằng tài khoản quản lý chợ.');
    }
    const method = req.method;
    const clean = field => typeof body[field] === 'string' ? body[field].trim() : '';
    const update = endpoint.match(/^\/(stalls|map)\/([\w-]+)$/);
    if (update && method === 'PUT') {
      const stall = stalls.find(item => item.ma_gian_hang === update[2]);
      if (!stall) return error(404, 'Không tìm thấy gian hàng.');
      if (update[1] === 'map') {
        for (const field of ['grid_row', 'grid_col', 'grid_floor']) {
          if (Number.isInteger(body[field])) stall[field] = body[field];
        }
      } else {
        if (!['dang_mo_cua', 'tam_nghi'].includes(body.status)) return error(400, 'Trạng thái không hợp lệ.');
        setStallStatus(stall, body.status);
        journal.unshift({ id: randomUUID(), stall: stallWithOwner(stall), note: clean('note'), time: new Date().toISOString() });
      }
      return ok(stallWithOwner(stall));
    }
    if (endpoint === '/grid-config' && method === 'PUT') {
      for (const field of ['rows', 'columns', 'cell_width', 'cell_height']) {
        if (Number.isInteger(body['grid_' + field]) && body['grid_' + field] > 0) grid[field] = body['grid_' + field];
      }
      return ok(grid);
    }
    if (endpoint === '/market' && method === 'GET') {
      return ok({ ...dashboard(manager), grid_rows: grid.rows, grid_columns: grid.columns,
        grid_cell_width: grid.cell_width, grid_cell_height: grid.cell_height });
    }
    if (endpoint === '/map' && method === 'GET') {
      return ok({ market: { ...market, grid_rows: grid.rows, grid_columns: grid.columns }, grid,
        stores: stalls.map(stallWithOwner), journal });
    }
    if (['/sellers', '/users'].includes(endpoint) && method === 'GET') {
      const list = stalls.map(entry => {
        const seller = sellers.find(item => item.ma_gian_hang === entry.ma_gian_hang) || {
          ma_nguoi_ban: entry.ma_gian_hang.replace(/^GH-/, ''), ma_gian_hang: entry.ma_gian_hang,
          ten_nguoi_dung: entry.ten_gian_hang, so_dien_thoai: entry.so_dien_thoai || '',
        };
        const stall = stalls.find(item => item.ma_gian_hang === seller.ma_gian_hang);
        return { ...seller, ma_nguoi_dung: seller.ma_nguoi_ban, sdt: seller.so_dien_thoai,
          dia_chi: stall?.dia_chi, tinh_trang: stall ? !open(stall) : true,
          gian_hang: stall ? [stallWithOwner(stall)] : [] };
      });
      const page = paginate(list, query);
      return sendJson(res, 200, { success: true, ...page,
        pagination: { ...page.meta, totalPages: Math.ceil(list.length / page.meta.limit) } });
    }
    if (endpoint === '/sellers' && method === 'POST') {
      const name = clean('ten_nguoi_dung');
      const address = clean('dia_chi');
      const phone = clean('sdt');
      const code = (clean('stall_code') || clean('vi_tri')).toUpperCase();
      const category = clean('category') || 'Khác';
      const tax = body.monthly_tax ?? 500000;
      if (!name || !address || !/^\+?\d{8,15}$/.test(phone) || !code ||
          !productTypes.includes(category) || !Number.isSafeInteger(tax) || tax <= 0) {
        return error(400, 'Vui lòng kiểm tra tên, địa chỉ, số điện thoại, số gian hàng và tiền thuế.');
      }
      if (stalls.some(stall => stall.stall_code === code)) return error(409, 'Số gian hàng đã tồn tại.');
      const id = 'GH-' + randomUUID().slice(0, 8);
      const stall = {
        ma_gian_hang: id, id, ma_cho: market.ma_cho, stall_code: code, vi_tri: code,
        ten_gian_hang: clean('ten_gian_hang') || 'Gian hàng ' + name, dia_chi: address,
        so_dien_thoai: phone, category, monthly_tax: tax, note: clean('note'),
        tinh_trang: 'dang_mo_cua', ngay_dang_ky: localDate(new Date()), so_san_pham: 0,
        cho: { ...market },
      };
      sellers.push({ ma_nguoi_ban: 'SELLER-' + id, ma_gian_hang: id, ten_nguoi_dung: name,
        ten_gian_hang: stall.ten_gian_hang, so_dien_thoai: phone });
      stalls.push(stall);
      return sendJson(res, 201, { success: true, data: stallWithOwner(stall) });
    }
    if (endpoint === '/taxes' && method === 'GET') {
      const month = /^\d{4}-(0[1-9]|1[0-2])$/.test(query.month || '') ? query.month : monthNow();
      return ok(stalls.map(stall => ({
        ...stallWithOwner(stall), receipt: receipts.find(item => item.month === month && item.stall.ma_gian_hang === stall.ma_gian_hang),
      })));
    }
    if (endpoint === '/taxes' && method === 'POST') {
      const stall = stalls.find(item => item.ma_gian_hang === body.stall_id);
      if (!stall) return error(404, 'Không tìm thấy gian hàng.');
      const month = clean('month');
      const { amount } = body;
      const payment = clean('method');
      if (!/^\d{4}-(0[1-9]|1[0-2])$/.test(month) || !Number.isSafeInteger(amount) || amount <= 0 ||
          !['Tiền mặt', 'Chuyển khoản'].includes(payment)) return error(400, 'Thông tin thu thuế chưa hợp lệ.');
      if (receipts.some(item => item.month === month && item.stall.ma_gian_hang === stall.ma_gian_hang)) {
        return error(409, 'Gian hàng đã thu thuế cho tháng này.');
      }
      const receipt = {
        id: 'HD-' + randomUUID().slice(0, 8).toUpperCase(), month, amount, stall: stallWithOwner(stall),
        method: payment, note: clean('note'), time: new Date().toISOString(), collector: manager.ten_nguoi_dung, market_name: market.ten_cho,
      };
      receipts.unshift(receipt);
      return sendJson(res, 201, { success: true, data: receipt });
    }
    if (endpoint === '/taxes/history' && method === 'GET') return ok(receipts);
    if (endpoint === '/profile' && method === 'GET') return ok(manager);
    if (endpoint === '/profile' && method === 'PUT') {
      const name = clean('name');
      const phone = clean('phone');
      const email = clean('email');
      if (!name || !/^\+?\d{8,15}$/.test(phone) || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        return error(400, 'Vui lòng nhập tên, số điện thoại và email hợp lệ.');
      }
      if (cloud && email !== cloud.email) return error(400, 'Vui lòng giữ email đăng nhập Firebase hiện tại.');
      const fields = { ten_nguoi_dung: name, user_name: name, sdt: phone, phone, email };
      if (cloud) return ok(await auth.updateProfile(cloud, fields));
      Object.assign(manager, fields);
      return ok(manager);
    }
    if (endpoint === '/password' && method === 'PUT') {
      const value = body.new_password;
      if (!validPassword(body.current_password)) return error(400, 'Mật khẩu hiện tại không chính xác.');
      if (typeof value !== 'string' || value.length < 8 || value.length > 256 ||
          !/[a-z]/.test(value) || !/[A-Z]/.test(value) || !/\d/.test(value) || !/[^A-Za-z0-9\s]/.test(value)) {
        return error(400, 'Mật khẩu mới chưa đáp ứng yêu cầu.');
      }
      password = passwordHash(value);
      return ok(null);
    }
    if (endpoint === '/sessions' && method === 'GET') {
      return ok(Array.from(sessions.values()).reverse().map(item => ({
        ...item, current: item === currentSession(req),
      })));
    }
    if (endpoint === '/sessions/current' && method === 'DELETE') {
      currentSession(req).revoked = true;
      return ok(null);
    }
    if (endpoint === '/sessions/others' && method === 'DELETE') {
      for (const item of sessions.values()) {
        if (item !== currentSession(req)) item.revoked = true;
      }
      return ok(null);
    }
    return error(404, 'Không tìm thấy chức năng.');
  }

  function commerceSnapshot() {
    return { grid, journal, receipts, sellers, stalls };
  }

  function restoreCommerce(data) {
    if (!data) return;
    Object.assign(grid, data.grid);
    for (const [target, saved] of [[journal, data.journal], [receipts, data.receipts],
      [sellers, data.sellers], [stalls, data.stalls]]) {
      if (Array.isArray(saved)) target.splice(0, target.length, ...saved);
    }
    for (const stall of stalls) setStallStatus(stall, stall.tinh_trang);
  }

  return { commerceSnapshot, restoreCommerce, handle, newSession, validPassword, isAdmin, currentSession };
}

module.exports = { createMarketManager };
