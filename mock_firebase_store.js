const { randomUUID } = require('node:crypto');
const { idOf } = require('./mock_order_activity');

const collections = {
  orders: (state) => state.orders.map((data, position) => [idOf(data), { position, data }]),
  cart: (state) => state.cart.map((data, position) => [data.cart_item_id, { position, data }]),
  ingredients: (state) => state.ingredients.map((data, position) => [data.ma_nguyen_lieu, { position, data }]),
  inventory: (state) => Object.entries(state.stallIngredients).flatMap(([stallId, offers]) =>
    offers.map((data, position) => [JSON.stringify([stallId, data.ma_nguyen_lieu]), { stallId, position, data }])),
};

function serializeState(state) {
  return Object.entries(collections).map(([name, entries]) => {
    const records = new Map();
    for (const [key, value] of entries(state)) {
      if (!key) throw new Error('DNGO Firebase: một bản ghi thiếu mã trong ' + name);
      const documentId = Buffer.from(String(key)).toString('base64url');
      if (records.has(documentId)) throw new Error('DNGO Firebase: trùng mã bản ghi trong ' + name);
      records.set(documentId, JSON.stringify(value));
    }
    return [name, records];
  });
}

function createFirebaseStore({ projectId, id = 'demo' }) {
  if (!projectId) throw new Error('Thiếu FIREBASE_PROJECT_ID.');
  if (!/^[a-zA-Z0-9_-]{1,120}$/.test(id)) throw new Error('DNGO_FIREBASE_STATE_ID không hợp lệ.');

  const { initializeApp } = require('firebase-admin/app');
  const { getFirestore } = require('firebase-admin/firestore');
  const app = initializeApp({ projectId }, 'dngo-' + randomUUID());
  const db = getFirestore(app);
  const root = db.collection('dngo_commerce').doc(id);
  let revision = null;
  let persisted = new Map();

  async function load() {
    const saved = await db.runTransaction(async transaction => {
      const metadataDoc = await transaction.get(root);
      if (!metadataDoc.exists) return null;

      const { revision: savedRevision, metadata } = metadataDoc.data();
      const [orders, cart, ingredients, offers] = await Promise.all(
        Object.keys(collections).map(async name => {
          const rows = await transaction.get(root.collection(name));
          return rows.docs.map(doc => doc.data()).sort((a, b) => a.position - b.position);
        }),
      );
      const stallIngredients = Object.fromEntries(metadata.stallIds.map(stallId => [stallId, []]));
      for (const offer of offers) stallIngredients[offer.stallId].push(offer.data);
      const { stallIds, ...state } = metadata;
      return {
        revision: savedRevision,
        state: {
          ...state,
          orders: orders.map(row => row.data),
          cart: cart.map(row => row.data),
          ingredients: ingredients.map(row => row.data),
          stallIngredients,
        },
      };
    }, { readOnly: true });

    revision = saved?.revision ?? null;
    persisted = new Map(saved ? serializeState(saved.state) : []);
    return saved?.state ?? null;
  }

  async function save(state) {
    const nextRevision = randomUUID();
    const { orders, cart, ingredients, stallIngredients, ...metadata } = state;
    const records = serializeState(state);

    try {
      await db.runTransaction(async transaction => {
        const current = (await transaction.get(root)).data()?.revision ?? null;
        if (current === nextRevision) return;
        if (current !== revision) throw new Error('Trạng thái Firestore đã thay đổi từ tiến trình khác.');

        for (const [name, next] of records) {
          const previous = persisted.get(name) ?? new Map();
          const collection = root.collection(name);
          for (const key of previous.keys()) {
            if (!next.has(key)) transaction.delete(collection.doc(key));
          }
          for (const [key, value] of next) {
            if (previous.get(key) !== value) transaction.set(collection.doc(key), JSON.parse(value));
          }
        }
        transaction.set(root, {
          revision: nextRevision,
          metadata: JSON.parse(JSON.stringify({ ...metadata, stallIds: Object.keys(stallIngredients) })),
        });
      });
    } catch (error) {
      if ((await root.get()).data()?.revision !== nextRevision) throw error;
    }
    revision = nextRevision;
    persisted = new Map(records);
  }

  return {
    load,
    save,
    async hasChanged() {
      const latest = await root.get();
      return (latest.get('revision') ?? null) !== revision;
    },
    close: async () => {
      const { deleteApp } = require('firebase-admin/app');
      await db.terminate();
      await deleteApp(app);
    },
  };
}

module.exports = { createFirebaseStore };
