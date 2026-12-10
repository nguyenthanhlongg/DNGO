const { randomUUID } = require('node:crypto');

function createSupabaseStore({ url, key, id = 'demo' }) {
  if (!url) throw new Error('Thiếu SUPABASE_URL.');
  const base = new URL(url);
  if (!['http:', 'https:'].includes(base.protocol)) throw new Error('SUPABASE_URL phải là URL HTTP(S).');
  if (!key?.startsWith('sb_secret_') && key?.split('.').length !== 3) {
    throw new Error('Cần SUPABASE_SECRET_KEY hoặc SUPABASE_SERVICE_ROLE_KEY ở phía máy chủ.');
  }

  async function rpc(name, args) {
    const response = await fetch(new URL('/rest/v1/rpc/' + name, base), {
      method: 'POST',
      headers: {
        apikey: key,
        ...(!key.startsWith('sb_secret_') && { Authorization: 'Bearer ' + key }),
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(args),
      signal: AbortSignal.timeout(12000),
    });
    if (!response.ok) throw new Error('Supabase ' + name + ' trả về HTTP ' + response.status);
    return response.json();
  }

  let revision = null;
  async function load() {
    const saved = await rpc('dngo_load_commerce', { p_id: id });
    revision = saved?.revision ?? null;
    return saved?.state ?? null;
  }

  async function save(state) {
    const next = randomUUID();
    const args = { p_id: id, p_expected: revision, p_revision: next, p_state: state };
    let committed;
    try {
      committed = await rpc('dngo_save_commerce', args);
    } catch (error) {
      const saved = await rpc('dngo_load_commerce', { p_id: id });
      if (saved?.revision !== next) throw error;
      committed = true;
    }
    if (committed !== true) throw new Error('Trạng thái Supabase đã thay đổi từ một tiến trình khác.');
    revision = next;
  }

  return { load, save };
}

module.exports = { createSupabaseStore };
