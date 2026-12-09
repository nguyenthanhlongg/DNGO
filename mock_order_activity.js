const { randomUUID } = require('node:crypto');

const labels = {
  placed: 'Đã đặt hàng',
  confirmed: 'Người bán đã xác nhận',
  accepted: 'Shipper đã nhận đơn',
  picked_up: 'Shipper đã lấy hàng',
  shipping: 'Đang giao hàng',
  delivered: 'Đã giao hàng',
  cancelled: 'Đã hủy đơn',
  delivery_failed: 'Giao hàng gặp sự cố',
  recorded_status: 'Ghi nhận trạng thái hiện tại',
};
const knownStatuses = {
  da_xac_nhan: 'confirmed', dang_giao: 'shipping', da_giao: 'delivered', hoan_tat: 'delivered', da_huy: 'cancelled',
};
const pending = order => ['chua_xac_nhan', 'cho_xac_nhan', 'pending'].includes(statusOf(order));
const statusOf = order => order.order_status || order.tinh_trang_don_hang;
const idOf = order => order.ma_don_hang || order.order_id;
const ownerOf = order => order.ma_nguoi_mua || order.nguoi_mua?.ma_nguoi_mua;
const itemsOf = order => order.chi_tiet_don_hang || order.nguyen_lieu || [];

function event(order, kind, role, { status, note = '', time = new Date().toISOString() } = {}) {
  if (status) order.order_status = order.tinh_trang_don_hang = status;
  const item = { id: randomUUID(), kind, order_id: idOf(order), title: labels[kind],
    status: statusOf(order), role, time, note };
  (order.timeline ??= []).push(item);
  return item;
}

function ensureHistory(order) {
  if (Array.isArray(order.timeline) && order.timeline.length) return order.timeline;
  const raw = order.ngay_tao;
  const created = raw && raw.replace(' ', 'T');
  const dated = created && /(?:Z|[+-]\d\d:\d\d)$/.test(created) ? created : created && created + 'Z';
  if (dated && Number.isFinite(Date.parse(dated))) {
    event(order, 'placed', 'buyer', { time: dated }).status = 'chua_xac_nhan';
  }
  const current = knownStatuses[statusOf(order)];
  if (current) {
    // Old orders do not carry timestamps for every status.
    const delivered = current === 'delivered' ? order.ngay_giao : null;
    event(order, current, 'system', { time: delivered || null });
  }
  return order.timeline ?? [];
}

function activityFor(orders, role, options = {}) {
  const result = [];
  for (const order of orders) {
    if (role === 'buyer' && ownerOf(order) !== options.buyerId) continue;
    if (role === 'seller' && !itemsOf(order).some(item => (item.ma_gian_hang || item.stall_id) === options.stallId)) continue;
    const available = role === 'shipper' && (order.ma_cho || 'C01') === options.marketId &&
      statusOf(order) === 'da_xac_nhan' && !order.ma_shipper;
    if (role === 'shipper' && order.ma_shipper !== options.shipperId && !available) continue;
    const events = ensureHistory(order);
    for (const item of events) {
      if (role === 'shipper' && available && item.kind !== 'confirmed') continue;
      result.push(item);
    }
  }
  return result.sort((a, b) => (Date.parse(b.time) || 0) - (Date.parse(a.time) || 0)).slice(0, 60);
}

module.exports = { event, ensureHistory, activityFor, pending, statusOf, idOf, ownerOf, itemsOf };
