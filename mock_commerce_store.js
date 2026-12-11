const fs = require('node:fs');
const path = require('node:path');
const { randomUUID } = require('node:crypto');

function readCommerceFile(file) {
  if (!file) return null;
  try {
    return JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch (error) {
    if (error.code === 'ENOENT') return null;
    throw error;
  }
}

function createFileCommerceStorage(file) {
  function save(state) {
    fs.mkdirSync(path.dirname(file), { recursive: true, mode: 0o700 });
    const temporary = file + '.' + randomUUID() + '.tmp';
    try {
      fs.writeFileSync(temporary, JSON.stringify(state), { flag: 'wx', mode: 0o600, flush: true });
      fs.renameSync(temporary, file);
    } finally {
      fs.rmSync(temporary, { force: true });
    }
  }

  return file && { load: () => readCommerceFile(file), save };
}

function createCommerceStore(storage, snapshot, restore) {
  function current() {
    return { ...snapshot(), version: 1 };
  }

  function apply(state) {
    if (state.version !== 1 || !Array.isArray(state.orders) || !Array.isArray(state.cart)) {
      throw new Error('Dữ liệu đơn hàng DNGO không đúng định dạng.');
    }
    restore(state);
  }

  let reloadNeeded = false;
  async function load(importFile) {
    if (!storage) return false;
    const saved = await storage.load();
    if (saved) {
      apply(saved);
    } else if (importFile) {
      const imported = readCommerceFile(importFile);
      if (!imported) throw new Error('Không tìm thấy DNGO_IMPORT_STATE_FILE.');
      apply(imported);
      await storage.save(current());
    }
    reloadNeeded = false;
    return Boolean(saved || importFile);
  }

  async function initialize() {
    try {
      await storage.save(current());
    } catch (error) {
      // A second process may have seeded the same empty database first.
      if (!await load()) throw error;
    }
  }

  function rollback(previous, error) {
    restore(previous);
    reloadNeeded = true;
    console.error('DNGO: lỗi ghi dữ liệu đơn hàng:', error.message);
    return { status: 503, data: { success: false, message: 'Chưa thể lưu thay đổi. Vui lòng thử lại.' } };
  }

  function beforeResponse(res) {
    if (!storage) return;
    const previous = structuredClone(snapshot());
    res.finishCommerce = (status, data) => {
      delete res.finishCommerce;
      if (status < 200 || status >= 300 || data.success === false) {
        restore(previous);
        return { status, data };
      }

      try {
        const pending = storage.save(current());
        if (pending) {
          return pending.then(() => ({ status, data }), error => rollback(previous, error));
        }
        return { status, data };
      } catch (error) {
        return rollback(previous, error);
      }
    };
  }

  let tail = Promise.resolve();
  function run(action) {
    const next = tail.then(async () => {
      if (reloadNeeded || await storage?.hasChanged?.()) await load();
      return action();
    });
    tail = next.catch(() => {});
    return next;
  }

  return { load, initialize, beforeResponse, run };
}

module.exports = { createCommerceStore, createFileCommerceStorage };
