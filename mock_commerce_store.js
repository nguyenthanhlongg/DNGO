const fs = require('node:fs');
const path = require('node:path');
const { randomUUID } = require('node:crypto');

function createCommerceStore(file, snapshot, restore) {
  function load() {
    if (!file) return;
    let raw;
    try {
      raw = fs.readFileSync(file, 'utf8');
    } catch (error) {
      if (error.code === 'ENOENT') return;
      throw error;
    }
    const state = JSON.parse(raw);
    if (state.version !== 1 || !Array.isArray(state.orders) || !Array.isArray(state.cart)) {
      throw new Error('Không thể đọc dữ liệu đơn hàng DNGO từ ' + file);
    }
    restore(state);
  }

  function save(state) {
    fs.mkdirSync(path.dirname(file), { recursive: true, mode: 0o700 });
    const temporary = file + '.' + randomUUID() + '.tmp';
    try {
      fs.writeFileSync(temporary, JSON.stringify({ ...state, version: 1 }), { flag: 'wx', mode: 0o600, flush: true });
      fs.renameSync(temporary, file);
    } finally {
      fs.rmSync(temporary, { force: true });
    }
  }

  function beforeResponse(res) {
    if (!file) return;
    const previous = structuredClone(snapshot());
    res.finishCommerce = (status, data) => {
      if (status < 200 || status >= 300 || data.success === false) {
        restore(previous);
        return { status, data };
      }
      try {
        save(snapshot());
        return { status, data };
      } catch (error) {
        restore(previous);
        console.error('DNGO: lỗi ghi dữ liệu đơn hàng:', error.message);
        return { status: 503, data: { success: false, message: 'Chưa thể lưu thay đổi. Vui lòng thử lại.' } };
      }
    };
  }

  return { load, beforeResponse };
}

module.exports = { createCommerceStore };
