const http = require('http');
const url = require('url');
const fs = require('fs');
const path = require('path');
const { randomUUID } = require('node:crypto');
const { createCommerceStore, createFileCommerceStorage } = require('./mock_commerce_store');
const { createSupabaseStore } = require('./mock_supabase_store');
const { createFirebaseStore } = require('./mock_firebase_store');
const { createFirebaseAuth, AuthFailure } = require('./mock_firebase_auth');
const { event, ensureHistory, activityFor, pending, statusOf, idOf, ownerOf, itemsOf } = require('./mock_order_activity');
const { expandCatalog, catalogRevision, addedIngredientIds } = require('./mock_catalog');
const { createMarketManager } = require('./mock_market_manager');
const { createShipper } = require('./mock_shipper');

const PORT = Number(process.env.DNGO_PORT || process.env.PORT || 8000);
const HOST = process.env.DNGO_HOST || '0.0.0.0';
const publicOrigin = process.env.RENDER_EXTERNAL_URL || process.env.DNGO_PUBLIC_ORIGIN;
if (process.env.RENDER === 'true' && (process.env.DNGO_AUTH !== 'firebase' ||
    process.env.DNGO_STORAGE !== 'firebase' || process.env.DNGO_ENABLE_DEMO_AUTH === '1')) {
  throw new Error('Render cần DNGO_AUTH=firebase và DNGO_STORAGE=firebase, với đăng nhập demo đã tắt.');
}

// ============================================================
// DATA MẪU
// ============================================================

const users = {
  nguoimua: {
    user_id: 'BUYER_001', ma_nguoi_dung: 'BUYER_001', sub: 'BUYER_001',
    buyer_id: 'BUYER_001', login_name: 'nguoimua', ten_dang_nhap: 'nguoimua',
    user_name: 'Nguyễn Văn Người Mua', ten_nguoi_dung: 'Nguyễn Văn Người Mua',
    role: 'nguoi_mua', vai_tro: 'nguoi_mua',
    phone: '0912345678', sdt: '0912345678',
    address: '123 Đường Hai Bà Trưng, Quận 1, TP.HCM',
    dia_chi: '123 Đường Hai Bà Trưng, Quận 1, TP.HCM',
    gender: 'M', gioi_tinh: 'M',
    ten_nguoi_dung_day_du: 'Nguyễn Văn Người Mua'
  },
  nguoiban: {
    user_id: 'SELLER_001', ma_nguoi_dung: 'SELLER_001', sub: 'SELLER_001',
    seller_id: 'SELLER_001', stall_id: 'GH01', ma_gian_hang: 'GH01',
    login_name: 'nguoiban', ten_dang_nhap: 'nguoiban',
    user_name: 'Trần Thị Người Bán', ten_nguoi_dung: 'Trần Thị Người Bán',
    role: 'nguoi_ban', vai_tro: 'nguoi_ban',
    phone: '0901234567', sdt: '0901234567',
    address: 'Kiot A12 - Chợ Bến Thành, Quận 1, TP.HCM',
    dia_chi: 'Kiot A12 - Chợ Bến Thành, Quận 1, TP.HCM',
    gender: 'F', gioi_tinh: 'F'
  },
  admin: {
    user_id: 'ADMIN_001', ma_nguoi_dung: 'ADMIN_001', sub: 'ADMIN_001',
    login_name: 'admin', ten_dang_nhap: 'admin',
    user_name: 'Ban Quản Lý Chợ Bến Thành', ten_nguoi_dung: 'Ban Quản Lý Chợ Bến Thành',
    role: 'quan_ly_cho', vai_tro: 'quan_ly_cho',
    phone: '0988888888', sdt: '0988888888', email: 'quanly@dngo.example',
    employee_code: 'MBR-2024-001', joined_at: '2024-11-15',
    address: 'Văn phòng BQL Chợ Bến Thành, Quận 1, TP.HCM',
    dia_chi: 'Văn phòng BQL Chợ Bến Thành, Quận 1, TP.HCM',
    gender: 'M', gioi_tinh: 'M'
  }
};

const categories = [
  { ma_nhom_nguyen_lieu: 'CAT01', category_id: 'CAT01', ten_nhom_nguyen_lieu: 'Thịt tươi sống', category_name: 'Thịt tươi sống', hinh_anh: 'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=300', so_nguyen_lieu: 12 },
  { ma_nhom_nguyen_lieu: 'CAT02', category_id: 'CAT02', ten_nhom_nguyen_lieu: 'Rau củ quả', category_name: 'Rau củ quả', hinh_anh: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=300', so_nguyen_lieu: 24 },
  { ma_nhom_nguyen_lieu: 'CAT03', category_id: 'CAT03', ten_nhom_nguyen_lieu: 'Hải sản tươi sống', category_name: 'Hải sản tươi sống', hinh_anh: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=300', so_nguyen_lieu: 18 },
  { ma_nhom_nguyen_lieu: 'CAT04', category_id: 'CAT04', ten_nhom_nguyen_lieu: 'Trái cây tươi', category_name: 'Trái cây tươi', hinh_anh: 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=300', so_nguyen_lieu: 15 },
  { ma_nhom_nguyen_lieu: 'CAT05', category_id: 'CAT05', ten_nhom_nguyen_lieu: 'Gia vị & Đồ khô', category_name: 'Gia vị & Đồ khô', hinh_anh: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=300', so_nguyen_lieu: 30 },
];

const ingredients = [
  { ma_nguyen_lieu: 'NL01', id: 'NL01', ten_nguyen_lieu: 'Thịt ba chỉ bò Úc', don_vi: 'Kg', ma_gian_hang: 'GH01', stall_id: 'GH01', ma_nhom_nguyen_lieu: 'CAT01', ten_nhom_nguyen_lieu: 'Thịt tươi sống', category_id: 'CAT01', so_gian_hang: 4, gia_goc: 220000, gia_cuoi: '220000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1603048588665-791ca8aea617?w=400' },
  { ma_nguyen_lieu: 'NL02', id: 'NL02', ten_nguyen_lieu: 'Thịt heo ba rọi rút sườn', don_vi: 'Kg', ma_gian_hang: 'GH01', stall_id: 'GH01', ma_nhom_nguyen_lieu: 'CAT01', ten_nhom_nguyen_lieu: 'Thịt tươi sống', category_id: 'CAT01', so_gian_hang: 6, gia_goc: 140000, gia_cuoi: '140000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=400' },
  { ma_nguyen_lieu: 'NL03', id: 'NL03', ten_nguyen_lieu: 'Rau muống hạt sạch', don_vi: 'Bó', ma_gian_hang: 'GH02', stall_id: 'GH02', ma_nhom_nguyen_lieu: 'CAT02', ten_nhom_nguyen_lieu: 'Rau củ quả', category_id: 'CAT02', so_gian_hang: 8, gia_goc: 15000, gia_cuoi: '15000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400' },
  { ma_nguyen_lieu: 'NL04', id: 'NL04', ten_nguyen_lieu: 'Cà chua bi Đà Lạt', don_vi: 'Kg', ma_gian_hang: 'GH02', stall_id: 'GH02', ma_nhom_nguyen_lieu: 'CAT02', ten_nhom_nguyen_lieu: 'Rau củ quả', category_id: 'CAT02', so_gian_hang: 5, gia_goc: 35000, gia_cuoi: '35000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400' },
  { ma_nguyen_lieu: 'NL05', id: 'NL05', ten_nguyen_lieu: 'Tôm sú sống tự nhiên', don_vi: 'Kg', ma_gian_hang: 'GH03', stall_id: 'GH03', ma_nhom_nguyen_lieu: 'CAT03', ten_nhom_nguyen_lieu: 'Hải sản tươi sống', category_id: 'CAT03', so_gian_hang: 3, gia_goc: 250000, gia_cuoi: '250000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?w=400' },
  { ma_nguyen_lieu: 'NL06', id: 'NL06', ten_nguyen_lieu: 'Cá hồi Na Uy phi lê', don_vi: 'Kg', ma_gian_hang: 'GH03', stall_id: 'GH03', ma_nhom_nguyen_lieu: 'CAT03', ten_nhom_nguyen_lieu: 'Hải sản tươi sống', category_id: 'CAT03', so_gian_hang: 2, gia_goc: 380000, gia_cuoi: '380000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=400' },
  { ma_nguyen_lieu: 'NL07', id: 'NL07', ten_nguyen_lieu: 'Xoài cát Hòa Lộc', don_vi: 'Kg', ma_gian_hang: 'GH02', stall_id: 'GH02', ma_nhom_nguyen_lieu: 'CAT04', ten_nhom_nguyen_lieu: 'Trái cây tươi', category_id: 'CAT04', so_gian_hang: 4, gia_goc: 80000, gia_cuoi: '80000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1501746877-14782df58970?w=400' },
  { ma_nguyen_lieu: 'NL08', id: 'NL08', ten_nguyen_lieu: 'Nước mắm Phú Quốc 35 độ', don_vi: 'Chai', ma_gian_hang: 'GH01', stall_id: 'GH01', ma_nhom_nguyen_lieu: 'CAT05', ten_nhom_nguyen_lieu: 'Gia vị & Đồ khô', category_id: 'CAT05', so_gian_hang: 7, gia_goc: 45000, gia_cuoi: '45000', ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400' },
];

const marketRegion = { ma_khu_vuc: 'KV01', phuong: 'Bến Thành', so_cho: 1 };
const market = {
  ma_cho: 'C01', ten_cho: 'Chợ Bến Thành', ma_khu_vuc: marketRegion.ma_khu_vuc,
  ten_khu_vuc: marketRegion.phuong, dia_chi: 'Phường Bến Thành, Quận 1, TP.HCM'
};

const stalls = [
  {
    ma_gian_hang: 'GH01', id: 'GH01', ten_gian_hang: 'Sạp Thịt Cô Ba', vi_tri: 'Khu A - Số 12',
    so_dien_thoai: '0901234567', dia_chi: 'Kiot A12 - Chợ Bến Thành',
    danh_gia: 4.9, rating: 4.9, tinh_trang: 'dang_mo_cua',
    so_san_pham: 15, so_danh_gia: 128, ma_cho: 'C01',
    hinh_anh: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=400',
    ngay_dang_ky: '2022-01-15',
    cho: { ma_cho: 'C01', ten_cho: 'Chợ Bến Thành', dia_chi: 'Phường Bến Thành, Quận 1, TP.HCM' }
  },
  {
    ma_gian_hang: 'GH02', id: 'GH02', ten_gian_hang: 'Vựa Rau Sạch Chú Bảy', vi_tri: 'Khu B - Số 05',
    so_dien_thoai: '0902345678', dia_chi: 'Kiot B05 - Chợ Bến Thành',
    danh_gia: 4.8, rating: 4.8, tinh_trang: 'dang_mo_cua',
    so_san_pham: 28, so_danh_gia: 203, ma_cho: 'C01',
    hinh_anh: 'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=400',
    ngay_dang_ky: '2021-06-20',
    cho: { ma_cho: 'C01', ten_cho: 'Chợ Bến Thành', dia_chi: 'Phường Bến Thành, Quận 1, TP.HCM' }
  },
  {
    ma_gian_hang: 'GH03', id: 'GH03', ten_gian_hang: 'Hải Sản Tươi Sống Đại Dương', vi_tri: 'Khu C - Số 01',
    so_dien_thoai: '0903456789', dia_chi: 'Kiot C01 - Chợ Bến Thành',
    danh_gia: 5.0, rating: 5.0, tinh_trang: 'dang_mo_cua',
    so_san_pham: 20, so_danh_gia: 89, ma_cho: 'C01',
    hinh_anh: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400',
    ngay_dang_ky: '2023-03-01',
    cho: { ma_cho: 'C01', ten_cho: 'Chợ Bến Thành', dia_chi: 'Phường Bến Thành, Quận 1, TP.HCM' }
  }
];

// Ingredients per stall for stall detail
const stallIngredients = {
  GH01: [
    { ma_nguyen_lieu: 'NL01', ten_nguyen_lieu: 'Thịt ba chỉ bò Úc', don_vi: 'Kg', don_vi_ban: 'Kg', ma_nhom_nguyen_lieu: 'CAT01', ten_nhom_nguyen_lieu: 'Thịt tươi sống', gia_goc: 220000, gia_cuoi: 220000, so_luong_ban: 50, phan_tram_giam_gia: 0, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1603048588665-791ca8aea617?w=400' },
    { ma_nguyen_lieu: 'NL02', ten_nguyen_lieu: 'Thịt heo ba rọi rút sườn', don_vi: 'Kg', don_vi_ban: 'Kg', ma_nhom_nguyen_lieu: 'CAT01', ten_nhom_nguyen_lieu: 'Thịt tươi sống', gia_goc: 140000, gia_cuoi: 133000, so_luong_ban: 30, phan_tram_giam_gia: 5, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=400' },
    { ma_nguyen_lieu: 'NL08', ten_nguyen_lieu: 'Nước mắm Phú Quốc 35 độ', don_vi: 'Chai', don_vi_ban: 'Chai', ma_nhom_nguyen_lieu: 'CAT05', ten_nhom_nguyen_lieu: 'Gia vị & Đồ khô', gia_goc: 45000, gia_cuoi: 45000, so_luong_ban: 60, phan_tram_giam_gia: 0, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400' },
  ],
  GH02: [
    { ma_nguyen_lieu: 'NL03', ten_nguyen_lieu: 'Rau muống hạt sạch', don_vi: 'Bó', ma_nhom_nguyen_lieu: 'CAT02', ten_nhom_nguyen_lieu: 'Rau củ quả', gia_goc: 15000, gia_cuoi: 15000, so_luong_ban: 100, phan_tram_giam_gia: 0, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400' },
    { ma_nguyen_lieu: 'NL04', ten_nguyen_lieu: 'Cà chua bi Đà Lạt', don_vi: 'Kg', ma_nhom_nguyen_lieu: 'CAT02', ten_nhom_nguyen_lieu: 'Rau củ quả', gia_goc: 35000, gia_cuoi: 35000, so_luong_ban: 60, phan_tram_giam_gia: 0, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400' },
  ],
  GH03: [
    { ma_nguyen_lieu: 'NL05', ten_nguyen_lieu: 'Tôm sú sống tự nhiên', don_vi: 'Kg', ma_nhom_nguyen_lieu: 'CAT03', ten_nhom_nguyen_lieu: 'Hải sản tươi sống', gia_goc: 250000, gia_cuoi: 237500, so_luong_ban: 20, phan_tram_giam_gia: 5, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?w=400' },
    { ma_nguyen_lieu: 'NL06', ten_nguyen_lieu: 'Cá hồi Na Uy phi lê', don_vi: 'Kg', ma_nhom_nguyen_lieu: 'CAT03', ten_nhom_nguyen_lieu: 'Hải sản tươi sống', gia_goc: 380000, gia_cuoi: 380000, so_luong_ban: 10, phan_tram_giam_gia: 0, ngay_cap_nhat: '2026-10-24', hinh_anh: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=400' },
  ]
};

// Sellers per ingredient for ingredient detail
const ingredientSellers = {
  NL01: [
    { ma_gian_hang: 'GH01', ten_gian_hang: 'Sạp Thịt Cô Ba', vi_tri: 'Khu A - Số 12', ma_cho: 'C01', gia_goc: 220000, gia_cuoi: '220000', hinh_anh: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=400', ngay_cap_nhat: '2026-10-24', so_luong_ban: 50, don_vi_ban: 'Kg', tinh_trang: 'dang_mo_cua' }
  ],
  NL02: [
    { ma_gian_hang: 'GH01', ten_gian_hang: 'Sạp Thịt Cô Ba', vi_tri: 'Khu A - Số 12', ma_cho: 'C01', gia_goc: 140000, gia_cuoi: '133000', hinh_anh: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=400', ngay_cap_nhat: '2026-10-24', so_luong_ban: 30, don_vi_ban: 'Kg', tinh_trang: 'dang_mo_cua' }
  ],
  NL03: [
    { ma_gian_hang: 'GH02', ten_gian_hang: 'Vựa Rau Sạch Chú Bảy', vi_tri: 'Khu B - Số 05', ma_cho: 'C01', gia_goc: 15000, gia_cuoi: '15000', hinh_anh: 'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=400', ngay_cap_nhat: '2026-10-24', so_luong_ban: 100, don_vi_ban: 'Bó', tinh_trang: 'dang_mo_cua' }
  ],
  NL04: [
    { ma_gian_hang: 'GH02', ten_gian_hang: 'Vựa Rau Sạch Chú Bảy', vi_tri: 'Khu B - Số 05', ma_cho: 'C01', gia_goc: 35000, gia_cuoi: '35000', hinh_anh: 'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=400', ngay_cap_nhat: '2026-10-24', so_luong_ban: 60, don_vi_ban: 'Kg', tinh_trang: 'dang_mo_cua' }
  ],
  NL05: [
    { ma_gian_hang: 'GH03', ten_gian_hang: 'Hải Sản Tươi Sống Đại Dương', vi_tri: 'Khu C - Số 01', ma_cho: 'C01', gia_goc: 250000, gia_cuoi: '237500', hinh_anh: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400', ngay_cap_nhat: '2026-10-24', so_luong_ban: 20, don_vi_ban: 'Kg', tinh_trang: 'dang_mo_cua' }
  ],
  NL06: [
    { ma_gian_hang: 'GH03', ten_gian_hang: 'Hải Sản Tươi Sống Đại Dương', vi_tri: 'Khu C - Số 01', ma_cho: 'C01', gia_goc: 380000, gia_cuoi: '380000', hinh_anh: 'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400', ngay_cap_nhat: '2026-10-24', so_luong_ban: 10, don_vi_ban: 'Kg', tinh_trang: 'dang_mo_cua' }
  ],
};

const timeSlots = [
  { id: 'KG01', time_slot_id: 'KG01', name: '07:00 - 09:00 (Sáng sớm)' },
  { id: 'KG02', time_slot_id: 'KG02', name: '09:00 - 11:00 (Buổi sáng)' },
  { id: 'KG03', time_slot_id: 'KG03', name: '15:00 - 17:00 (Buổi chiều)' }
];

// In-memory cart
let cartItems = [];
let orderIdCounter = 1003;

const now = new Date();
const todayISO = now.toISOString();

const orders = [
  {
    order_id: 'DH001', ma_don_hang: 'DH001',
    tong_tien: 255000, total_price: 255000,
    tinh_trang_don_hang: 'chua_xac_nhan', order_status: 'chua_xac_nhan',
    ngay_tao: todayISO.replace('T', ' ').substring(0, 19),
    delivery_time: todayISO,
    thoi_gian_giao_hang: todayISO,
    delivery_address: JSON.stringify({ name: 'Nguyễn Văn Người Mua', phone: '0912345678', address: '123 Đường Hai Bà Trưng, Quận 1, TP.HCM' }),
    dia_chi_giao_hang: JSON.stringify({ name: 'Nguyễn Văn Người Mua', phone: '0912345678', address: '123 Đường Hai Bà Trưng, Quận 1, TP.HCM' }),
    nguoi_mua: { ma_nguoi_mua: 'BUYER_001', ten_nguoi_dung: 'Nguyễn Văn Người Mua', sdt: '0912345678' },
    thanh_toan: { hinh_thuc: 'tien_mat', hinh_thuc_text: 'Tiền mặt khi nhận hàng (COD)', da_thanh_toan: false },
    nguyen_lieu: [
      { ma_nguyen_lieu: 'NL01', ten_nguyen_lieu: 'Thịt ba chỉ bò Úc', so_luong: 1, don_gia: 220000, gia_cuoi: 220000, thanh_tien: 220000 },
      { ma_nguyen_lieu: 'NL04', ten_nguyen_lieu: 'Cà chua bi Đà Lạt', so_luong: 1, don_gia: 35000, gia_cuoi: 35000, thanh_tien: 35000 }
    ],
    chi_tiet_don_hang: [
      { ma_nguyen_lieu: 'NL01', ten_nguyen_lieu: 'Thịt ba chỉ bò Úc', so_luong: 1, don_gia: 220000, gia_cuoi: 220000, thanh_tien: 220000 },
      { ma_nguyen_lieu: 'NL04', ten_nguyen_lieu: 'Cà chua bi Đà Lạt', so_luong: 1, don_gia: 35000, gia_cuoi: 35000, thanh_tien: 35000 }
    ]
  },
  {
    order_id: 'DH002', ma_don_hang: 'DH002',
    tong_tien: 570000, total_price: 570000,
    tinh_trang_don_hang: 'dang_giao', order_status: 'dang_giao',
    ngay_tao: todayISO.replace('T', ' ').substring(0, 19),
    delivery_time: todayISO,
    thoi_gian_giao_hang: todayISO,
    delivery_address: JSON.stringify({ name: 'Trần Thị Khách Hàng', phone: '0988776655', address: '456 Đường Lê Lợi, Quận 1, TP.HCM' }),
    dia_chi_giao_hang: JSON.stringify({ name: 'Trần Thị Khách Hàng', phone: '0988776655', address: '456 Đường Lê Lợi, Quận 1, TP.HCM' }),
    nguoi_mua: { ma_nguoi_mua: 'BUYER_002', ten_nguoi_dung: 'Trần Thị Khách Hàng', sdt: '0988776655' },
    thanh_toan: { hinh_thuc: 'vnpay', hinh_thuc_text: 'Thanh toán VNPay', da_thanh_toan: true },
    nguyen_lieu: [
      { ma_nguyen_lieu: 'NL05', ten_nguyen_lieu: 'Tôm sú sống tự nhiên', so_luong: 2, don_gia: 250000, gia_cuoi: 250000, thanh_tien: 500000 },
      { ma_nguyen_lieu: 'NL03', ten_nguyen_lieu: 'Rau muống hạt sạch', so_luong: 2, don_gia: 15000, gia_cuoi: 15000, thanh_tien: 30000 },
      { ma_nguyen_lieu: 'NL08', ten_nguyen_lieu: 'Nước mắm Phú Quốc 35 độ', so_luong: 1, don_gia: 40000, gia_cuoi: 40000, thanh_tien: 40000 }
    ],
    chi_tiet_don_hang: [
      { ma_nguyen_lieu: 'NL05', ten_nguyen_lieu: 'Tôm sú sống tự nhiên', so_luong: 2, don_gia: 250000, gia_cuoi: 250000, thanh_tien: 500000 },
      { ma_nguyen_lieu: 'NL03', ten_nguyen_lieu: 'Rau muống hạt sạch', so_luong: 2, don_gia: 15000, gia_cuoi: 15000, thanh_tien: 30000 },
      { ma_nguyen_lieu: 'NL08', ten_nguyen_lieu: 'Nước mắm Phú Quốc 35 độ', so_luong: 1, don_gia: 40000, gia_cuoi: 40000, thanh_tien: 40000 }
    ]
  },
  {
    order_id: 'DH003', ma_don_hang: 'DH003',
    tong_tien: 380000, total_price: 380000,
    tinh_trang_don_hang: 'hoan_tat', order_status: 'hoan_tat',
    ngay_tao: '2026-10-23 10:00:00',
    delivery_time: '2026-10-23T11:30:00Z',
    thoi_gian_giao_hang: '2026-10-23T11:30:00Z',
    delivery_address: JSON.stringify({ name: 'Lê Văn Khách', phone: '0933221100', address: '789 Nguyễn Thị Minh Khai, Quận 3, TP.HCM' }),
    dia_chi_giao_hang: JSON.stringify({ name: 'Lê Văn Khách', phone: '0933221100', address: '789 Nguyễn Thị Minh Khai, Quận 3, TP.HCM' }),
    nguoi_mua: { ma_nguoi_mua: 'BUYER_003', ten_nguoi_dung: 'Lê Văn Khách', sdt: '0933221100' },
    thanh_toan: { hinh_thuc: 'tien_mat', hinh_thuc_text: 'Tiền mặt khi nhận hàng (COD)', da_thanh_toan: true },
    nguyen_lieu: [
      { ma_nguyen_lieu: 'NL06', ten_nguyen_lieu: 'Cá hồi Na Uy phi lê', so_luong: 1, don_gia: 380000, gia_cuoi: 380000, thanh_tien: 380000 }
    ],
    chi_tiet_don_hang: [
      { ma_nguyen_lieu: 'NL06', ten_nguyen_lieu: 'Cá hồi Na Uy phi lê', so_luong: 1, don_gia: 380000, gia_cuoi: 380000, thanh_tien: 380000 }
    ]
  }
];

// Mon an (dish) categories + dishes
const monAnCategories = [
  { ma_danh_muc_mon_an: 'DM01', ten_danh_muc_mon_an: 'Cơm', so_mon_an: 8, hinh_anh: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=300' },
  { ma_danh_muc_mon_an: 'DM02', ten_danh_muc_mon_an: 'Bún & Phở', so_mon_an: 12, hinh_anh: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=300' },
  { ma_danh_muc_mon_an: 'DM03', ten_danh_muc_mon_an: 'Canh & Lẩu', so_mon_an: 6, hinh_anh: 'https://images.unsplash.com/photo-1585325701956-60dd9c8553bc?w=300' },
  { ma_danh_muc_mon_an: 'DM04', ten_danh_muc_mon_an: 'Xào & Chiên', so_mon_an: 9, hinh_anh: 'https://images.unsplash.com/photo-1496116218417-1a781b1c416c?w=300' },
  { ma_danh_muc_mon_an: 'DM05', ten_danh_muc_mon_an: 'Salad & Gỏi', so_mon_an: 5, hinh_anh: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300' },
];

const monAnList = [
  {
    ma_mon_an: 'MA06', ten_mon_an: 'Bún bò Huế',
    hinh_anh: `http://localhost:${PORT}/demo-images/bun-bo-hue.png`,
    mo_ta: 'Bún bò Huế có nước dùng thơm sả, vị đậm của mắm ruốc, ăn cùng thịt bò, bún sợi to và rau sống.',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM02', ten_danh_muc_mon_an: 'Bún & Phở' }],
    khoang_thoi_gian: 40, do_kho: 'Dễ', khau_phan_tieu_chuan: 4, calories: 460,
  },
  {
    ma_mon_an: 'MA01', ten_mon_an: 'Cơm tấm sườn bì chả',
    hinh_anh: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=400',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM01', ten_danh_muc_mon_an: 'Cơm' }],
    khoang_thoi_gian: 30, do_kho: 'Trung bình', khau_phan_tieu_chuan: 2, calories: 650,
  },
  {
    ma_mon_an: 'MA02', ten_mon_an: 'Phở bò tái chín đặc biệt',
    hinh_anh: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=400',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM02', ten_danh_muc_mon_an: 'Bún & Phở' }],
    khoang_thoi_gian: 60, do_kho: 'Khó', khau_phan_tieu_chuan: 4, calories: 420,
  },
  {
    ma_mon_an: 'MA03', ten_mon_an: 'Canh chua cá lóc',
    hinh_anh: 'https://images.unsplash.com/photo-1585325701956-60dd9c8553bc?w=400',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM03', ten_danh_muc_mon_an: 'Canh & Lẩu' }],
    khoang_thoi_gian: 25, do_kho: 'Dễ', khau_phan_tieu_chuan: 3, calories: 280,
  },
  {
    ma_mon_an: 'MA04', ten_mon_an: 'Tôm sú hấp sả',
    hinh_anh: 'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?w=400',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM04', ten_danh_muc_mon_an: 'Xào & Chiên' }],
    khoang_thoi_gian: 15, do_kho: 'Dễ', khau_phan_tieu_chuan: 2, calories: 180,
  },
  {
    ma_mon_an: 'MA05', ten_mon_an: 'Cá hồi áp chảo sốt cam',
    hinh_anh: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=400',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM04', ten_danh_muc_mon_an: 'Xào & Chiên' }],
    khoang_thoi_gian: 20, do_kho: 'Trung bình', khau_phan_tieu_chuan: 2, calories: 350,
  },
  {
    ma_mon_an: 'MA18', ten_mon_an: 'Gỏi xoài tôm thịt',
    hinh_anh: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
    danh_muc: [{ ma_danh_muc_mon_an: 'DM05', ten_danh_muc_mon_an: 'Salad & Gỏi' }],
    khoang_thoi_gian: 20, do_kho: 'Dễ', khau_phan_tieu_chuan: 4, calories: 220,
  },
];

expandCatalog({
  ingredients, categories, stalls, stallIngredients, ingredientSellers,
  dishes: monAnList, dishCategories: monAnCategories,
  photo: file => `http://localhost:${PORT}/demo-images/${file}`,
});

const sellersList = [
  { ma_nguoi_ban: 'SELLER_001', ten_nguoi_dung: 'Trần Thị Người Bán', ten_gian_hang: 'Sạp Thịt Cô Ba', ma_gian_hang: 'GH01', trang_thai: 'dang_hoat_dong', ngay_dang_ky: '2022-01-15', so_dien_thoai: '0901234567' },
  { ma_nguoi_ban: 'SELLER_002', ten_nguoi_dung: 'Lê Văn Bảy', ten_gian_hang: 'Vựa Rau Sạch Chú Bảy', ma_gian_hang: 'GH02', trang_thai: 'dang_hoat_dong', ngay_dang_ky: '2021-06-20', so_dien_thoai: '0902345678' },
  { ma_nguoi_ban: 'SELLER_003', ten_nguoi_dung: 'Phạm Thị Đại Dương', ten_gian_hang: 'Hải Sản Tươi Sống Đại Dương', ma_gian_hang: 'GH03', trang_thai: 'dang_hoat_dong', ngay_dang_ky: '2023-03-01', so_dien_thoai: '0903456789' },
];

// ============================================================
// SERVER
// ============================================================

function plainText(value) {
  return String(value).trim().toLowerCase().normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd');
}

function demoChat(res, request) {
  const question = plainText(request.message ?? '');
  const mentionedDish = monAnList.find(dish => question.includes(plainText(dish.ten_mon_an)));
  const rememberedDish = monAnList.find(dish => dish.ma_mon_an === request.conversation_id);
  const dish = mentionedDish || rememberedDish;
  const response = { success: true, conversation_id: dish?.ma_mon_an || 'demo' };

  if (!dish) {
    return sendJson(res, 200, {
      ...response, response_type: 'suggestions',
      message: 'Bạn muốn thử món nào hôm nay?',
      options: monAnList.slice(0, 3).map(item => item.ten_mon_an)
    });
  }

  if (mentionedDish) {
    return sendJson(res, 200, {
      ...response, message: 'Bạn thích khẩu vị miền nào?',
      options: ['Bắc', 'Trung', 'Nam']
    });
  }

  if (['bac', 'trung', 'nam'].includes(question)) {
    return sendJson(res, 200, {
      ...response, message: `Bạn muốn nấu ${dish.ten_mon_an} cho mấy người?`,
      options: ['1 người', '3 người', '4 người']
    });
  }

  const servings = question.match(/^(\d+) nguoi$/);
  const selected = dish.nguyen_lieu.flatMap(item => {
    const ingredient = ingredients.find(entry => entry.ma_nguyen_lieu === item.ma_nguyen_lieu);
    const stall = stalls.find(entry => entry.ma_gian_hang === ingredient?.ma_gian_hang);
    if (!ingredient || !stall) return [];
    const ratio = servings ? Number(servings[1]) / dish.khau_phan_tieu_chuan : 1;
    return [{
      ma_nguyen_lieu: ingredient.ma_nguyen_lieu,
      ten_nguyen_lieu: ingredient.ten_nguyen_lieu,
      hinh_anh: ingredient.hinh_anh,
      dinh_luong: `${Math.round(item.so_luong * ratio * 100) / 100} ${item.don_vi}`,
      gian_hang_suggest: {
        ma_gian_hang: stall.ma_gian_hang, ten_gian_hang: stall.ten_gian_hang,
        vi_tri: stall.vi_tri, gia: String(ingredient.gia_cuoi),
        don_vi_ban: ingredient.don_vi, so_luong: 1
      },
      actions: {
        can_view_detail: true, can_add_to_cart: true,
        detail_endpoint: `/api/buyer/nguyen-lieu/${ingredient.ma_nguyen_lieu}`,
        add_to_cart_endpoint: '/api/buyer/cart/items'
      }
    }];
  });

  return sendJson(res, 200, {
    ...response, response_type: 'suggestions',
    message: servings
      ? `Nguyên liệu có tại chợ cho ${servings[1]} người:`
      : `Một số nguyên liệu để nấu ${dish.ten_mon_an}:`,
    suggestions: { mon_an: [dish], nguyen_lieu: selected }
  });
}

function sendJson(res, statusCode, data) {
  const result = res.finishCommerce?.(statusCode, data);
  if (result instanceof Promise) {
    res.commercePending = result.then(saved => writeJson(res, saved.status, saved.data));
    return res.commercePending;
  }
  return writeJson(res, result?.status ?? statusCode, result?.data ?? data);
}

function writeJson(res, statusCode, data) {
  // Older snapshots contain loopback URLs for bundled catalog images.
  const json = JSON.stringify(data, publicOrigin ? (_, value) =>
    typeof value === 'string' && /^http:\/\/(localhost|127\.0\.0\.1):\d+\/demo-images\//.test(value)
      ? new URL(new URL(value).pathname, publicOrigin).href : value : undefined);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, PATCH, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, Accept, X-Requested-With',
    'Content-Length': Buffer.byteLength(json)
  });
  res.end(json);
}

function meta(list, page = 1, limit = 12) {
  return { page, limit, total: list.length, hasNext: list.length > limit };
}

function authenticatedUser(req) {
  if (req.firebaseProfile) return req.firebaseProfile;
  if (!demoAllowed(req)) return null;
  if (shipper.session(req)?.active) return shipper.profile;
  if (marketManager.isAdmin(req) && !marketManager.currentSession(req).revoked) return users.admin;
  const bearer = req.headers.authorization || '';
  if (firebaseAuth) {
    if (bearer === 'Bearer ' + demoTokens.nguoimua) return users.nguoimua;
    if (bearer === 'Bearer ' + demoTokens.nguoiban) return users.nguoiban;
    return null;
  }
  const key = /^Bearer dngo_local_([A-Za-z0-9+/=]+)(?:_\d+)?$/.exec(bearer)?.[1];
  const decoded = key && Buffer.from(key, 'base64').toString('utf8');
  return Object.hasOwn(users, decoded) ? users[decoded] : null;
}

function activeUser(req) {
  return authenticatedUser(req) || (firebaseAuth ? null : users.nguoimua);
}

const demoTokens = { nguoimua: randomUUID(), nguoiban: randomUUID() };

function demoAllowed(req) {
  if (!firebaseAuth) return true;
  if (process.env.DNGO_ENABLE_DEMO_AUTH !== '1' ||
      !['127.0.0.1', '::1', '::ffff:127.0.0.1'].includes(req.socket.remoteAddress)) return false;
  const origin = req.headers.origin;
  if (!origin) return true;
  try {
    return ['127.0.0.1', 'localhost', '[::1]'].includes(new URL(origin).hostname);
  } catch (_) {
    return false;
  }
}

function sellerStall(profile) {
  if (!profile?.firebase_uid) return stalls.find(stall => stall.id === profile?.stall_id);
  const existing = stalls.find(stall => stall.id === profile.stall_id);
  return existing || {
    id: profile.stall_id, ma_gian_hang: profile.stall_id,
    ten_gian_hang: profile.ten_nguoi_dung, ma_cho: market.ma_cho, cho: market,
    tinh_trang: 'dang_mo_cua', so_san_pham: 0, so_danh_gia: 0, rating: 0, danh_gia: 0,
  };
}

function sellerOrderItems(order, stallId) {
  return itemsOf(order).filter(item => (item.ma_gian_hang || item.stall_id ||
    ingredients.find(entry => entry.ma_nguyen_lieu === item.ma_nguyen_lieu)?.ma_gian_hang) === stallId);
}

function sellerOrder(order, stallId) {
  const items = sellerOrderItems(order, stallId);
  const total = items.reduce((sum, item) => sum + Number(item.thanh_tien ??
    Number(item.so_luong || 0) * Number(item.don_gia || item.gia_cuoi || 0)), 0);
  const { reserved_stock, ...details } = order;
  return { ...details, nguyen_lieu: items, chi_tiet_don_hang: items, items,
    tong_tien: total, total_price: total, timeline: ensureHistory(order) };
}

function paginate(list, query) {
  const page = Math.max(1, parseInt(query.page, 10) || 1);
  const limit = Math.min(100, Math.max(1, parseInt(query.limit, 10) || 12));
  const start = (page - 1) * limit;
  return {
    data: list.slice(start, start + limit),
    meta: { page, limit, total: list.length, hasNext: start + limit < list.length },
  };
}

function setStallStatus(stall, status) {
  stall.tinh_trang = status;
  for (const sellers of Object.values(ingredientSellers)) {
    for (const seller of sellers) {
      if (seller.ma_gian_hang === stall.ma_gian_hang) seller.tinh_trang = status;
    }
  }
}

const marketManager = createMarketManager({ market, stalls, sellers: sellersList, orders, users, sendJson, paginate, setStallStatus });

const shipper = createShipper({ orders, stalls, market, ingredients, sendJson });
const stateFile = process.env.DNGO_STATE_FILE === ':memory:'
  ? null
  : process.env.DNGO_STATE_FILE || path.join(__dirname, '.dngo-data', `commerce-${PORT}.json`);

const pantrySeed = ingredients.filter(item => addedIngredientIds.has(item.ma_nguyen_lieu));
const pantryOffers = Object.fromEntries(Object.entries(stallIngredients).map(([id, rows]) => [
  id, rows.filter(item => addedIngredientIds.has(item.ma_nguyen_lieu)),
]));

const catalogPhotos = new Map(ingredients.map(item => [item.ma_nguyen_lieu, item.hinh_anh]));
const replacedIngredientPhotos = {
  NL05: 'ingredient-09.webp',
  'NLX-muc-la': 'pantry-15.jpg',
  'NLX-bo-than': 'pantry-07.jpg',
};

function refreshSavedIngredientPhotos() {
  function refresh(item) {
    const id = item.ma_nguyen_lieu ?? item.ingredient_id;
    const current = item.hinh_anh;
    const seed = catalogPhotos.get(id);
    if (!seed) return;
    const previousFile = typeof current === 'string'
      ? /\/demo-images\/([^/?#]+)(?:[?#].*)?$/.exec(current)?.[1]
      : null;
    if (!current || previousFile?.startsWith('group-') ||
        (previousFile && previousFile === replacedIngredientPhotos[id])) {
      item.hinh_anh = seed;
    }
  }

  ingredients.forEach(refresh);
  Object.values(stallIngredients).forEach(offers => offers.forEach(refresh));
  cartItems.forEach(refresh);
  for (const order of orders) {
    for (const rows of [order.nguyen_lieu, order.chi_tiet_don_hang, order.items]) {
      if (Array.isArray(rows)) rows.forEach(refresh);
    }
  }
}

function commerceSnapshot() {
  return { orders, cart: cartItems, orderIdCounter, ingredients, stallIngredients, catalogRevision, shipper: shipper.commerceSnapshot(),
    manager: marketManager.commerceSnapshot(),
  };
}

function restoreCommerce(data) {
  orders.splice(0, orders.length, ...data.orders);
  cartItems = data.cart;
  orderIdCounter = Math.max(1003, data.orderIdCounter || 0,
    ...orders.map(order => /^DH(\d+)$/.exec(idOf(order))?.[1]).filter(Boolean).map(id => Number(id) + 1));
  if (data.ingredients) ingredients.splice(0, ingredients.length, ...data.ingredients);
  if (data.stallIngredients) {
    for (const id of Object.keys(stallIngredients)) delete stallIngredients[id];
    Object.assign(stallIngredients, data.stallIngredients);
  }
  if ((data.catalogRevision ?? 1) < 2) {
    const ids = new Set(ingredients.map(item => item.ma_nguyen_lieu));
    ingredients.push(...structuredClone(pantrySeed.filter(item => !ids.has(item.ma_nguyen_lieu))));
    for (const [id, seeded] of Object.entries(pantryOffers)) {
      const offers = (stallIngredients[id] ??= []);
      const offerIds = new Set(offers.map(item => item.ma_nguyen_lieu));
      offers.push(...structuredClone(seeded.filter(item => !offerIds.has(item.ma_nguyen_lieu))));
    }
  }
  if (data.manager) {
    marketManager.restoreCommerce(data.manager);
  } else {
    for (let index = stalls.length - 1; index >= 0; index--) {
      if (stalls[index].id.startsWith('GH-')) stalls.splice(index, 1);
    }
    stalls.push(...(data.registeredStalls || []));
  }
  shipper.restoreCommerce(data.shipper);
}

const supabaseKey = process.env.SUPABASE_SECRET_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY;
const storageName = process.env.DNGO_STORAGE || (
  process.env.FIREBASE_PROJECT_ID ? 'firebase' :
    process.env.SUPABASE_URL || supabaseKey ? 'supabase' :
      stateFile ? 'json' : 'memory'
);
const cloudStorage = storageName === 'supabase' || storageName === 'firebase';

function createStorage() {
  switch (storageName) {
    case 'firebase':
      return createFirebaseStore({
        projectId: process.env.FIREBASE_PROJECT_ID,
        id: process.env.DNGO_FIREBASE_STATE_ID,
      });
    case 'supabase':
      return createSupabaseStore({
        url: process.env.SUPABASE_URL, key: supabaseKey, id: process.env.DNGO_SUPABASE_STATE_ID,
      });
    case 'json':
      if (!stateFile) throw new Error('Chế độ json cần DNGO_STATE_FILE là một đường dẫn.');
      return createFileCommerceStorage(stateFile);
    case 'memory':
      return null;
    default:
      throw new Error('DNGO_STORAGE phải là firebase, supabase, json hoặc memory.');
  }
}

const storage = createStorage();
const commerce = createCommerceStore(storage, commerceSnapshot, restoreCommerce);
const firebaseAuth = process.env.DNGO_AUTH === 'firebase' ? createFirebaseAuth({
  projectId: process.env.FIREBASE_PROJECT_ID,
  apiKey: process.env.FIREBASE_WEB_API_KEY,
  emulatorHost: process.env.FIREBASE_AUTH_EMULATOR_HOST,
}) : null;

function writesCommerce(method, pathname) {
  if (method === 'GET') return false;
  return /^\/api\/market-manager\/(?:stalls\/[^/]+|map\/[^/]+|sellers|taxes|grid-config)$/.test(pathname) ||
    pathname === '/api/seller/stall/status' || /^\/api\/buyer\/cart(?:\/|$)/.test(pathname) ||
    (method === 'DELETE' && /^\/api\/(?:buyer\/)?orders\/[^/]+$/.test(pathname)) ||
    /^\/api\/seller\/orders\/[^/]+\/(confirm|reject)$/.test(pathname) ||
    /^\/api\/seller\/(?:products|nguyen-lieu)(?:\/[^/]+)?$/.test(pathname) ||
    /^\/api\/shipper\/(?:orders\/[^/]+\/(?:accept|pickup|start|deliver|report)|market|settlements)$/.test(pathname);
}

function offerFor(ingredientId, stallId) {
  return stallIngredients[stallId]?.find(item => item.ma_nguyen_lieu === ingredientId);
}

function availableOffers(id) {
  return stalls.flatMap(stall => {
    const offer = offerFor(id, stall.ma_gian_hang);
    if (!offer) return [];
    return [{
      ...offer, ma_gian_hang: stall.ma_gian_hang, ten_gian_hang: stall.ten_gian_hang,
      vi_tri: stall.vi_tri, ma_cho: stall.ma_cho, gia_cuoi: String(offer.gia_cuoi),
      tinh_trang: stall.tinh_trang,
    }];
  }).sort((a, b) =>
    Number(b.tinh_trang === 'dang_mo_cua' && b.so_luong_ban > 0) -
    Number(a.tinh_trang === 'dang_mo_cua' && a.so_luong_ban > 0) ||
    Number(a.gia_cuoi) - Number(b.gia_cuoi));
}

function adjustStock(offer, change) {
  offer.so_luong_ban = Math.round((Number(offer.so_luong_ban) + change) * 1e6) / 1e6;
}

function restoreReservedStock(order) {
  for (const reserved of order.reserved_stock || []) {
    const offer = offerFor(reserved.ingredient_id, reserved.stall_id);
    if (offer && Number.isFinite(Number(offer.so_luong_ban))) {
      adjustStock(offer, reserved.quantity);
    }
  }
  delete order.reserved_stock;
}

const ownsCartItem = (item, buyerId) => (item.buyer_id || 'BUYER_001') === buyerId;

function addCartItem(offer, stall, quantity, buyerId) {
  const ingredientId = offer.ma_nguyen_lieu;
  const stallId = stall.ma_gian_hang;
  const existing = cartItems.find(item => ownsCartItem(item, buyerId) && item.ingredient_id === ingredientId && item.stall_id === stallId);
  const price = Number(offer.gia_cuoi);
  if (existing) {
    existing.cart_quantity += quantity;
    existing.price = price;
    existing.line_total = price * existing.cart_quantity;
    return;
  }
  cartItems.push({
    cart_item_id: 'CI_' + randomUUID(), buyer_id: buyerId, ingredient_id: ingredientId, ingredient_name: offer.ten_nguyen_lieu,
    stall_id: stallId, stall_name: stall.ten_gian_hang, ma_cho: stall.ma_cho, cart_quantity: quantity,
    price, line_total: price * quantity, unit: offer.don_vi_ban || offer.don_vi, hinh_anh: offer.hinh_anh,
  });
}

function orderForBuyer(order) {
  return {
    ...order, timeline: ensureHistory(order),
    thanh_toan: order.thanh_toan && {
      ...order.thanh_toan, hinh_thuc_thanh_toan: order.thanh_toan.hinh_thuc_thanh_toan || order.thanh_toan.hinh_thuc,
      tinh_trang_thanh_toan: order.thanh_toan.tinh_trang_thanh_toan ||
        (order.thanh_toan.da_thanh_toan ? 'da_thanh_toan' : 'chua_thanh_toan'),
    },
    can_cancel: pending(order) && order.thanh_toan?.da_thanh_toan !== true,
    items: order.items ?? itemsOf(order).map(item => {
      const ingredient = ingredients.find(entry => entry.ma_nguyen_lieu === item.ma_nguyen_lieu);
      const stallId = item.ma_gian_hang || ingredient?.ma_gian_hang || '';
      const stall = stalls.find(entry => entry.ma_gian_hang === stallId);
      return { ...item, ma_gian_hang: stallId, don_vi_ban: item.don_vi || ingredient?.don_vi,
        nguyen_lieu: { ten_nguyen_lieu: item.ten_nguyen_lieu || ingredient?.ten_nguyen_lieu,
          hinh_anh: item.hinh_anh || ingredient?.hinh_anh },
        gian_hang: stall && { ten_gian_hang: stall.ten_gian_hang },
      };
    }),
  };
}

const server = http.createServer((req, res) => {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, PATCH, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization, Accept, X-Requested-With'
    });
    return res.end();
  }

  const parsedUrl = url.parse(req.url, true);
  let pathname = parsedUrl.pathname || '/';
  if (pathname.length > 1 && pathname.endsWith('/')) pathname = pathname.slice(0, -1);
  const q = parsedUrl.query;

  const catalogImage = pathname.match(/^\/demo-images\/((?:dish|ingredient)-\d{2}\.webp|(?:food|pantry|group)-\d{2}\.jpg|(?:recipe|grocery)-[a-z0-9]+(?:-[a-z0-9]+)*\.jpg|shop_(?:header_banner|seller_[12])\.png|bun-bo-hue\.png)$/);
  if (catalogImage && req.method === 'GET') {
    const file = catalogImage[1];
    const asset = /\.(webp|jpg)$/.test(file) ? `catalog/${file}`
      : file === 'bun-bo-hue.png' ? 'product_bun_bo_hue.png' : file;
    fs.readFile(path.join(__dirname, 'assets/img', asset), (error, image) => {
      if (error) {
        sendJson(res, 404, { success: false, message: 'Không tìm thấy ảnh' });
        return;
      }
      res.writeHead(200, {
        'Content-Type': file.endsWith('.webp') ? 'image/webp' : file.endsWith('.jpg') ? 'image/jpeg' : 'image/png',
        'Access-Control-Allow-Origin': '*',
        'Cache-Control': 'public, max-age=3600',
      });
      res.end(image);
    });
    return;
  }

  if (pathname.startsWith('/demo-images/')) {
    return sendJson(res, 404, { success: false, message: 'Không tìm thấy ảnh' });
  }

  console.log(`[${new Date().toLocaleTimeString()}] ${req.method} ${pathname}`);

  let body = '';
  req.on('data', chunk => { body += chunk; });
  req.on('end', async () => {
    try {
      const bearer = /^Bearer ([^ ]+)$/.exec(req.headers.authorization || '')?.[1];
      if (firebaseAuth && bearer?.split('.').length === 3) {
        req.firebaseProfile = await firebaseAuth.verify(bearer);
      }
      if (cloudStorage && pathname !== '/' && pathname !== '/health' &&
          !pathname.startsWith('/api/auth/') && pathname !== '/api/user/profile') {
        await commerce.run(async () => {
          try {
            await dispatch();
          } catch (error) {
            if (!res.finishCommerce) throw error;
            await sendFailure(error);
          }
          return res.commercePending;
        });
      } else {
        await dispatch();
      }
    } catch (error) {
      if (!res.headersSent) await sendFailure(error);
    }
  });

  function sendFailure(error) {
    if (error instanceof AuthFailure) {
      return sendJson(res, error.status, { success: false, message: error.message });
    }
    console.error('DNGO: lỗi xử lý yêu cầu:', error.code || error.name);
    return sendJson(res, 503, { success: false, message: 'Chưa thể xử lý yêu cầu. Vui lòng thử lại.' });
  }

  async function dispatch() {
    let j = {};
    try { if (body) j = JSON.parse(body); } catch (_) {}
    const user = activeUser(req);
    if (firebaseAuth) {
      const driverRoute = pathname.startsWith(shipper.prefix);
      const managerRoute = pathname.startsWith('/api/market-manager/');
      const buyerRoute = /^\/api\/(?:buyer\/cart|(?:buyer\/)?orders)(?:\/|$)/.test(pathname);
      const sellerRoute = pathname.startsWith('/api/seller/');
      const profileRoute = ['/api/auth/me', '/api/auth/profile', '/api/user/profile'].includes(pathname);
      if ((buyerRoute || sellerRoute || profileRoute || driverRoute || managerRoute) && !user) {
        return sendJson(res, 401, { success: false, message: 'Vui lòng đăng nhập.' });
      }
      if ((managerRoute && (user.role !== 'quan_ly_cho' || (user.firebase_uid && user.ma_cho !== market.ma_cho))) ||
          (driverRoute && user.role !== 'shipper') || (buyerRoute && user.role !== 'nguoi_mua') || (sellerRoute && user.role !== 'nguoi_ban')) {
        return sendJson(res, 403, { success: false, message: 'Tài khoản không có quyền thực hiện thao tác này.' });
      }
    }
    const buyerId = user?.buyer_id || 'BUYER_001';
    const sellerStallId = user?.stall_id || 'GH01';
    const sellerOrders = () => firebaseAuth
      ? orders.filter(order => sellerOrderItems(order, sellerStallId).length > 0)
      : orders;
    const cart = () => cartItems.filter(item => ownsCartItem(item, buyerId));
    if (req.firebaseProfile && /^\/api\/(?:market-manager|shipper)\/(?:password|sessions(?:\/(?:current|others))?)$/.test(pathname)) {
      const endpoint = pathname.split('/').slice(3).join('/');
      if (endpoint === 'password' && req.method === 'PUT') {
        await firebaseAuth.changePassword(user, j);
        return sendJson(res, 200, { success: true, data: null });
      }
      if (endpoint === 'sessions/current' && req.method === 'DELETE') {
        // Firebase clients sign out by clearing their local ID and refresh tokens.
        return sendJson(res, 200, { success: true, data: null });
      }
      return sendJson(res, 501, { success: false, message: 'Quản lý lịch sử phiên Firebase chưa được hỗ trợ.' });
    }
    if (writesCommerce(req.method, pathname) && !(req.firebaseProfile && pathname === '/api/shipper/market')) commerce.beforeResponse(res);

    // ─── HEALTH ─────────────────────────────────────────────────
    if (pathname === '/' || pathname === '/health') {
      return sendJson(res, 200, { status: 'ok', app: 'DNGO Demo Backend', storage: storageName, auth: firebaseAuth ? 'firebase' : 'demo', time: new Date().toISOString() });
    }

    // ─── AUTH ────────────────────────────────────────────────────
    if (pathname === '/api/auth/login' && req.method === 'POST') {
      const input = j.ten_dang_nhap ?? j.username;
      const username = typeof input === 'string' ? input.trim().toLowerCase() : '';
      if (firebaseAuth) {
        const demoAccount = Object.hasOwn(demoTokens, username) || ['admin', 'shipper'].includes(username);
        if (!demoAccount || !demoAllowed(req)) return sendJson(res, 200, await firebaseAuth.login(j));
        if (Object.hasOwn(demoTokens, username)) {
          if ((j.mat_khau ?? j.password) !== 'demo123') {
            return sendJson(res, 401, { success: false, message: 'Sai tên đăng nhập hoặc mật khẩu.' });
          }
          return sendJson(res, 200, { token: demoTokens[username], data: users[username] });
        }
      }
      if (username === 'shipper') return shipper.signIn(req, res, j);
      if (username === 'admin') {
        if (!marketManager.validPassword(j.mat_khau || j.password)) {
          return sendJson(res, 401, { message: 'Sai tên đăng nhập hoặc mật khẩu.' });
        }
        return sendJson(res, 200, { token: marketManager.newSession(req), data: users.admin });
      }
      let userData = users[username];
      if (!userData) {
        // Dynamic user based on name patterns
        let role = 'nguoi_mua';
        if (username.includes('ban') || username.includes('sell')) role = 'nguoi_ban';
        userData = {
          user_id: 'USR_' + Math.floor(Math.random() * 9000 + 1000),
          ma_nguoi_dung: 'USR_DYN',
          sub: 'USR_DYN',
          buyer_id: 'BUYER_DYN',
          login_name: username,
          ten_dang_nhap: username,
          user_name: username,
          ten_nguoi_dung: username,
          role, vai_tro: role,
          phone: '0900000000', sdt: '0900000000',
          address: 'TP.HCM', dia_chi: 'TP.HCM',
          gender: 'M', gioi_tinh: 'M'
        };
      }
      const token = 'dngo_local_' + Buffer.from(username).toString('base64') + '_' + Date.now();
      return sendJson(res, 200, { token, data: userData });
    }

    if (pathname === '/api/auth/refresh' && req.method === 'POST' && firebaseAuth) {
      return sendJson(res, 200, await firebaseAuth.refresh(j.refresh_token));
    }

    if (pathname === '/api/auth/register' && req.method === 'POST') {
      if (firebaseAuth) return sendJson(res, 201, await firebaseAuth.register(j));
      const username = j.ten_dang_nhap || 'user_new';
      const role = j.role || 'nguoi_mua';
      return sendJson(res, 201, {
        token: 'dngo_local_' + Buffer.from(username).toString('base64'),
        data: {
          sub: 'USR_NEW', user_id: 'USR_NEW', ma_nguoi_dung: 'USR_NEW',
          buyer_id: 'BUYER_NEW', role, vai_tro: role,
          login_name: username, ten_dang_nhap: username,
          user_name: j.ten_nguoi_dung || username,
          ten_nguoi_dung: j.ten_nguoi_dung || username
        }
      });
    }

    if (pathname === '/api/auth/me') {
      if (marketManager.currentSession(req)?.revoked || shipper.session(req)?.active === false) {
        return sendJson(res, 401, { message: 'Phiên đăng nhập đã bị hủy.' });
      }
      return sendJson(res, 200, { data: user });
    }

    if (pathname.startsWith(shipper.prefix)) return shipper.handle(req, res, pathname, q, j, firebaseAuth);

    if (['/api/buyer/notifications', '/api/seller/notifications'].includes(pathname) && req.method === 'GET') {
      const user = authenticatedUser(req);
      const buyer = pathname.includes('/buyer/');
      if (!user || user.role !== (buyer ? 'nguoi_mua' : 'nguoi_ban')) {
        return sendJson(res, 401, { success: false, message: 'Vui lòng đăng nhập đúng vai trò.' });
      }
      return sendJson(res, 200, { success: true, data: activityFor(orders, buyer ? 'buyer' : 'seller', {
        buyerId: user.buyer_id, stallId: user.stall_id,
      }) });
    }

    // ─── BUYER: CATEGORIES ──────────────────────────────────────
    if (pathname === '/api/buyer/danh-muc-nguyen-lieu') {
      return sendJson(res, 200, { data: categories, meta: meta(categories) });
    }

    if (pathname === '/api/buyer/danh-muc-mon-an') {
      return sendJson(res, 200, { data: monAnCategories, meta: meta(monAnCategories) });
    }

    // ─── BUYER: INGREDIENTS ─────────────────────────────────────
    if (pathname === '/api/buyer/nguyen-lieu' && req.method === 'GET') {
      let list = [...ingredients];
      if (q.ma_nhom_nguyen_lieu) list = list.filter(i => i.ma_nhom_nguyen_lieu === q.ma_nhom_nguyen_lieu);
      if (q.search) list = list.filter(i => plainText(i.ten_nguyen_lieu).includes(plainText(q.search)));
      if (q.ma_cho && q.ma_cho !== market.ma_cho) list = [];
      return sendJson(res, 200, paginate(list, q));
    }

    // Detail: /api/buyer/nguyen-lieu/{id}
    const ingDetailMatch = pathname.match(/^\/api\/buyer\/nguyen-lieu\/([^\/]+)$/);
    if (ingDetailMatch) {
      const id = ingDetailMatch[1];
      const ing = ingredients.find(i => i.ma_nguyen_lieu === id);
      if (!ing) return sendJson(res, 404, { success: false, message: 'Không tìm thấy nguyên liệu' });
      const sellers = availableOffers(id);
      return sendJson(res, 200, {
        success: true,
        detail: {
          ma_nguyen_lieu: ing.ma_nguyen_lieu,
          ten_nguyen_lieu: ing.ten_nguyen_lieu,
          don_vi: ing.don_vi,
          ma_nhom_nguyen_lieu: ing.ma_nhom_nguyen_lieu,
          ten_nhom_nguyen_lieu: ing.ten_nhom_nguyen_lieu,
          so_gian_hang: sellers.length,
          gia_goc: ing.gia_goc,
          gia_cuoi: ing.gia_cuoi,
          ngay_cap_nhat_moi_nhat: ing.ngay_cap_nhat,
          hinh_anh_moi_nhat: ing.hinh_anh
        },
        sellers: {
          data: sellers,
          meta: { page: 1, limit: 12, total: sellers.length, hasNext: false }
        }
      });
    }

    // ─── BUYER: DISHES ──────────────────────────────────────────
    if (pathname === '/api/buyer/mon-an' && req.method === 'GET') {
      let list = [...monAnList];
      if (q.ma_danh_muc_mon_an) list = list.filter(m => m.danh_muc && m.danh_muc.some(d => d.ma_danh_muc_mon_an === q.ma_danh_muc_mon_an));
      if (q.search) list = list.filter(m => plainText(m.ten_mon_an).includes(plainText(q.search)));
      return sendJson(res, 200, paginate(list, q));
    }

    const monAnDetailMatch = pathname.match(/^\/api\/buyer\/mon-an\/([^\/]+)$/);
    if (monAnDetailMatch) {
      const id = monAnDetailMatch[1];
      const dish = monAnList.find(m => m.ma_mon_an === id);
      if (!dish) return sendJson(res, 404, { success: false, message: 'Không tìm thấy món ăn' });
      const standard = dish.khau_phan_tieu_chuan || 2;
      const requested = Number(q.khau_phan);
      const servings = Number.isInteger(requested) && requested > 0 ? Math.min(requested, 50) : standard;
      const measures = (dish.nguyen_lieu || []).map(measure => {
        const ingredient = ingredients.find(item => item.ma_nguyen_lieu === measure.ma_nguyen_lieu);
        const suppliers = availableOffers(measure.ma_nguyen_lieu);
        const first = suppliers[0];
        const amount = Math.round(measure.so_luong * servings / standard * 100) / 100;
        return {
          ...measure, so_luong: amount, dinh_luong: String(amount), hinh_anh: ingredient?.hinh_anh || measure.hinh_anh,
          gia: first ? Number(first.gia_cuoi) : null, don_vi_ban: first?.don_vi_ban || measure.don_vi_ban,
          gian_hang: suppliers,
        };
      });
      return sendJson(res, 200, {
        success: true,
        detail: {
          ma_mon_an: dish.ma_mon_an,
          ten_mon_an: dish.ten_mon_an,
          hinh_anh_moi_nhat: dish.hinh_anh,
          hinh_anh: dish.hinh_anh,
          khoang_thoi_gian: dish.khoang_thoi_gian || 30,
          do_kho: dish.do_kho || 'Trung bình',
          khau_phan_tieu_chuan: standard,
          khau_phan_hien_tai: servings,
          calories: dish.calories ?? null,
          mo_ta: dish.mo_ta,
          so_che: dish.so_che,
          cach_thuc_hien: dish.cach_thuc_hien || '',
          cach_dung: dish.cach_dung,
          danh_muc: dish.danh_muc || [],
          nguyen_lieu: measures
        }
      });
    }

    if (pathname === '/api/buyer/khu-vuc' && req.method === 'GET') {
      const regions = [marketRegion];
      return sendJson(res, 200, { data: regions, meta: meta(regions) });
    }

    if (pathname === '/api/buyer/cho' && req.method === 'GET') {
      const markets = !q.ma_khu_vuc || q.ma_khu_vuc === market.ma_khu_vuc
        ? [{ ...market, so_gian_hang: stalls.length }]
        : [];
      return sendJson(res, 200, { data: markets, meta: meta(markets) });
    }

    // ─── BUYER: STALLS ──────────────────────────────────────────
    if (pathname === '/api/buyer/gian-hang' && req.method === 'GET') {
      return sendJson(res, 200, { data: stalls, meta: meta(stalls, 1, 30) });
    }

    const stallDetailMatch = pathname.match(/^\/api\/buyer\/gian-hang\/([^\/]+)$/);
    if (stallDetailMatch) {
      const id = stallDetailMatch[1];
      const stall = stalls.find(s => s.ma_gian_hang === id) || stalls[0];
      const products = stallIngredients[stall.ma_gian_hang] || [];
      return sendJson(res, 200, {
        success: true,
        detail: {
          ma_gian_hang: stall.ma_gian_hang,
          ten_gian_hang: stall.ten_gian_hang,
          vi_tri: stall.vi_tri,
          hinh_anh: stall.hinh_anh,
          danh_gia_tb: stall.danh_gia,
          ngay_dang_ky: stall.ngay_dang_ky,
          so_san_pham: stall.so_san_pham,
          so_danh_gia: stall.so_danh_gia,
          tinh_trang: stall.tinh_trang,
          cho: stall.cho
        },
        san_pham: {
          data: products,
          meta: { page: 1, limit: 12, total: products.length, hasNext: false }
        }
      });
    }

    // ─── BUYER: TIME SLOTS ──────────────────────────────────────
    if (pathname === '/api/buyer/time-slots') {
      return sendJson(res, 200, timeSlots);
    }

    // ─── BUYER: CART ────────────────────────────────────────────
    if (pathname === '/api/buyer/cart' || pathname === '/api/buyer/cart/') {
      if (req.method === 'GET') {
        const items = cart();
        const total = items.reduce((sum, item) => sum + item.price * item.cart_quantity, 0);
        return sendJson(res, 200, {
          success: true,
          cart_id: buyerId === 'BUYER_001' ? 'CART_001' : 'CART_' + buyerId,
          total_amount: total,
          items
        });
      }
    }

    if (pathname === '/api/buyer/cart/items' && req.method === 'POST') {
      const ingId = j.ingredient_id;
      const stallId = j.stall_id;
      const qty = Number(j.cart_quantity ?? 1);
      const ing = ingredients.find(i => i.ma_nguyen_lieu === ingId);
      const stall = stalls.find(s => s.ma_gian_hang === stallId);
      const offer = stallIngredients[stallId]?.find(item => item.ma_nguyen_lieu === ingId);
      if (!ing || !stall || !offer || !Number.isFinite(qty) || qty <= 0) {
        return sendJson(res, 400, { success: false, message: 'Mặt hàng hoặc số lượng không hợp lệ' });
      }
      const inCart = cart().find(item => item.ingredient_id === ingId && item.stall_id === stallId)?.cart_quantity || 0;
      if (offer.so_luong_ban != null && inCart + qty > Number(offer.so_luong_ban)) {
        return sendJson(res, 409, { success: false, message: 'Gian hàng không còn đủ số lượng.' });
      }
      addCartItem(offer, stall, qty, buyerId);
      return sendJson(res, 200, { success: true, message: 'Thêm vào giỏ hàng thành công!' });
    }

    if (pathname === '/api/buyer/cart/checkout' && req.method === 'POST') {
      
      let recipientObj = j.recipient || {};
      let recipientName = recipientObj.name || user?.ten_nguoi_dung || 'Nguyễn Văn Người Mua';
      let recipientPhone = recipientObj.phone || user?.sdt || '0912345678';
      let recipientAddress = j.delivery_address || recipientObj.address || '123 Đường Hai Bà Trưng, Quận 1, TP.HCM';

      const selections = Array.isArray(j.selected_items) ? j.selected_items : [];
      const accountCart = cart();
      const chosen = selections.length
        ? accountCart.filter(item => selections.some(selection =>
            item.ingredient_id === selection.ingredient_id && item.stall_id === selection.stall_id))
        : accountCart;
      if (!chosen.length || (selections.length && chosen.length !== selections.length)) {
        return sendJson(res, 400, { success: false, message: 'Mặt hàng đã chọn không còn trong giỏ.' });
      }

      const checked = chosen.map(item => ({ item, offer: offerFor(item.ingredient_id, item.stall_id) }));
      const unavailable = checked.find(({ item, offer }) =>
        !offer || (offer.so_luong_ban != null && item.cart_quantity > Number(offer.so_luong_ban)));
      if (unavailable) {
        return sendJson(res, 409, { success: false, message: `Không còn đủ ${unavailable.item.ingredient_name}.` });
      }
      const reservedStock = [];
      const orderItems = checked.map(({ item, offer }) => {
        if (offer.so_luong_ban != null) {
          adjustStock(offer, -item.cart_quantity);
          reservedStock.push({ ingredient_id: item.ingredient_id, stall_id: item.stall_id, quantity: item.cart_quantity });
        }
        const price = Number(offer.gia_cuoi);
        return {
          ma_nguyen_lieu: item.ingredient_id, ten_nguyen_lieu: item.ingredient_name,
          ma_gian_hang: item.stall_id, don_vi: item.unit || offer.don_vi, so_luong: item.cart_quantity,
          don_gia: price, gia_cuoi: price, thanh_tien: price * item.cart_quantity, hinh_anh: item.hinh_anh,
        };
      });

      const total = orderItems.reduce((s, it) => s + it.thanh_tien, 0);

      const orderId = 'DH' + (orderIdCounter++);
      const maThanhToan = 'PAY_' + randomUUID();
      const newOrder = {
        order_id: orderId,
        ma_don_hang: orderId,
        tong_tien: total,
        total_price: total,
        tinh_trang_don_hang: 'chua_xac_nhan',
        order_status: 'chua_xac_nhan',
        ngay_tao: new Date().toISOString().replace('T', ' ').substring(0, 19),
        delivery_time: new Date().toISOString(),
        thoi_gian_giao_hang: new Date().toISOString(),
        delivery_address: JSON.stringify({
          name: recipientName,
          phone: recipientPhone,
          address: recipientAddress
        }),
        dia_chi_giao_hang: JSON.stringify({
          name: recipientName,
          phone: recipientPhone,
          address: recipientAddress
        }),
        reserved_stock: reservedStock,
        nguoi_mua: {
          ma_nguoi_mua: buyerId,
          ten_nguoi_dung: recipientName,
          sdt: recipientPhone
        },
        thanh_toan: {
          hinh_thuc: j.payment_method || 'tien_mat',
          hinh_thuc_text: (j.payment_method === 'vnpay') ? 'VNPay' : 'Tiền mặt khi nhận hàng (COD)',
          da_thanh_toan: j.payment_method === 'vnpay',
          ma_thanh_toan: maThanhToan
        },
        nguyen_lieu: orderItems,
        chi_tiet_don_hang: orderItems
      };

      // ĐỒNG BỘ: Thêm ngay đơn hàng mới vào đầu danh sách để cả Người Mua và Người Bán đều thấy
      event(newOrder, 'placed', 'buyer');
      orders.unshift(newOrder);

      // Xóa giỏ hàng
      cartItems = cartItems.filter(item => !chosen.includes(item));

      return sendJson(res, 200, {
        success: true,
        order_id: orderId,
        ma_don_hang: orderId,
        ma_thanh_toan: maThanhToan,
        tong_tien: total,
        items_checkout: orderItems.length,
        items_remaining: cart().length,
        message: 'Đặt hàng thành công!'
      });
    }

    // ─── VNPAY PAYMENT ──────────────────────────────────────────
    if (pathname === '/vnpay/checkout' || pathname === '/api/payment/vnpay/checkout') {
      const maThanhToan = j.order_id || 'PAY_' + Date.now();
      return sendJson(res, 200, {
        success: true,
        redirect: (publicOrigin || `http://localhost:${PORT}`) + '/vnpay/mock-success?ma_thanh_toan=' + encodeURIComponent(maThanhToan),
        ma_thanh_toan: maThanhToan,
        amount: 220000
      });
    }

    if (pathname === '/vnpay/mock-success' || pathname === '/vnpay/success') {
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
      return res.end(`
        <!DOCTYPE html>
        <html>
          <head><meta charset="utf-8"><title>Thanh toán VNPay thành công</title></head>
          <body style="font-family: -apple-system, sans-serif; text-align: center; padding: 60px 20px;">
            <div style="font-size: 64px;">✅</div>
            <h1 style="color: #00B40F; margin: 16px 0;">Thanh toán VNPay thành công!</h1>
            <p style="color: #666; font-size: 16px;">Đơn hàng của bạn đã được ghi nhận và gửi đến tiểu thương.</p>
            <p style="margin-top: 32px;"><a href="javascript:window.close()" style="background: #00B40F; color: white; padding: 12px 24px; border-radius: 8px; text-decoration: none; font-weight: bold;">Quay lại ứng dụng</a></p>
          </body>
        </html>
      `);
    }

    if (pathname === '/vnpay/return') {
      return sendJson(res, 200, {
        success: true,
        message: 'Giao dịch thành công',
        ma_don_hang: q.ma_don_hang || (orders[0] ? orders[0].ma_don_hang : 'DH1001'),
        clear_cart: true
      });
    }

    // ─── REVIEWS ────────────────────────────────────────────────
    if (pathname.includes('/reviews')) {
      return sendJson(res, 200, {
        success: true,
        data: [
          { ma_danh_gia: 'DG01', ten_nguoi_mua: 'Nguyễn Văn Người Mua', so_sao: 5, noi_dung: 'Thịt bò rất tươi, thái đều đẹp mắt!', ngay_tao: '2026-10-23' },
          { ma_danh_gia: 'DG02', ten_nguoi_mua: 'Trần Thị Khách', so_sao: 5, noi_dung: 'Sạp giao hàng siêu nhanh, rất uy tín', ngay_tao: '2026-10-22' }
        ],
        rating: 4.9,
        total_reviews: 48
      });
    }

    const cartItemMatch = pathname.match(/^\/api\/buyer\/cart\/([^/]+)$/);
    if ((pathname === '/api/buyer/cart' || cartItemMatch) &&
        ['PUT', 'DELETE'].includes(req.method)) {
      const item = cart().find(entry => cartItemMatch
        ? entry.cart_item_id === cartItemMatch[1]
        : entry.ingredient_id === q.ingredient_id && entry.stall_id === q.stall_id);
      if (!item) return sendJson(res, 404, { success: false, message: 'Không tìm thấy sản phẩm trong giỏ.' });
      if (req.method === 'DELETE') {
        cartItems = cartItems.filter(entry => entry !== item);
        return sendJson(res, 200, { success: true, message: 'Đã xóa khỏi giỏ hàng' });
      }
      const quantity = Number(j.cart_quantity);
      const offer = offerFor(item.ingredient_id, item.stall_id);
      if (!offer || !Number.isFinite(quantity) || quantity <= 0) {
        return sendJson(res, 400, { success: false, message: 'Sản phẩm hoặc số lượng không hợp lệ.' });
      }
      if (offer.so_luong_ban != null && quantity > Number(offer.so_luong_ban)) {
        return sendJson(res, 409, { success: false, message: 'Gian hàng không còn đủ số lượng.' });
      }
      item.cart_quantity = quantity;
      item.line_total = item.price * item.cart_quantity;
      return sendJson(res, 200, { success: true });
    }

    // ─── BUYER: ORDERS ──────────────────────────────────────────
    if (pathname === '/api/buyer/orders' || pathname === '/api/orders') {
      if (req.method === 'GET') {
        const ownOrders = firebaseAuth ? orders.filter(order => ownerOf(order) === buyerId) : orders;
        return sendJson(res, 200, { success: true, ...paginate(ownOrders, q) });
      }
    }

    const orderDetailMatch = pathname.match(/^\/api\/orders\/([^\/]+)$/) || pathname.match(/^\/api\/buyer\/orders\/([^\/]+)$/);
    if (orderDetailMatch && req.method === 'GET') {
      const id = orderDetailMatch[1];
      const order = orders.find(item => idOf(item) === id && (!firebaseAuth || ownerOf(item) === buyerId));
      if (!order) return sendJson(res, 404, { success: false, message: 'Không tìm thấy đơn hàng.' });
      const buyer = authenticatedUser(req);
      const data = orderForBuyer(order);
      data.can_cancel = data.can_cancel && ownerOf(order) === buyer?.buyer_id;
      return sendJson(res, 200, { success: true, order: data, data, ma_don_hang: id,
        trang_thai: statusOf(order), tong_tien: order.tong_tien });
    }

    if (orderDetailMatch && req.method === 'DELETE') {
      const buyer = authenticatedUser(req);
      if (!buyer || buyer.role !== 'nguoi_mua') {
        return sendJson(res, 401, { success: false, message: 'Vui lòng đăng nhập với vai trò người mua.' });
      }
      const order = orders.find(item => idOf(item) === orderDetailMatch[1] && ownerOf(item) === buyer.buyer_id);
      if (!order) return sendJson(res, 404, { success: false, message: 'Không tìm thấy đơn hàng của bạn.' });
      if (statusOf(order) === 'da_huy' && order.cancelled_by === 'buyer') {
        return sendJson(res, 200, { success: true, message: 'Đơn hàng đã được hủy.', so_mat_hang: order.restored_items });
      }
      if (!pending(order) || order.thanh_toan?.da_thanh_toan === true) {
        return sendJson(res, 409, { success: false, message: 'Chỉ có thể tự hủy đơn chưa thanh toán đang chờ xác nhận.' });
      }
      restoreReservedStock(order);
      let restored = 0;
      for (const item of itemsOf(order)) {
        const ingredient = ingredients.find(entry => entry.ma_nguyen_lieu === item.ma_nguyen_lieu);
        const stallId = item.ma_gian_hang || ingredient?.ma_gian_hang;
        const offer = offerFor(item.ma_nguyen_lieu, stallId);
        const stall = stalls.find(entry => entry.ma_gian_hang === stallId);
        if (!offer || !stall || !Number.isFinite(Number(item.so_luong)) || Number(item.so_luong) <= 0) continue;
        addCartItem(offer, stall, Number(item.so_luong), buyer.buyer_id);
        restored++;
      }
      const reason = typeof j.reason === 'string' ? j.reason.trim().slice(0, 200) : '';
      order.cancelled_by = 'buyer';
      order.restored_items = restored;
      event(order, 'cancelled', 'buyer', { status: 'da_huy', note: reason });
      return sendJson(res, 200, { success: true, message: 'Đã hủy đơn hàng.', so_mat_hang: restored, data: orderForBuyer(order) });
    }

    // ─── SELLER: ORDERS & SYNC ──────────────────────────────────
    if (pathname === '/api/seller/orders') {
      const statusFilter = q.status;
      let filtered = sellerOrders();
      if (statusFilter) {
        const statuses = ['da_giao', 'hoan_tat'].includes(statusFilter) ? ['da_giao', 'hoan_tat'] : [statusFilter];
        filtered = filtered.filter(o => statuses.includes(o.order_status) || statuses.includes(o.tinh_trang_don_hang));
      }
      return sendJson(res, 200, {
        success: true,
        data: filtered.map(order => firebaseAuth ? sellerOrder(order, sellerStallId) : { ...order, timeline: ensureHistory(order) }),
        meta: meta(filtered, 1, 50)
      });
    }

    // Confirm order endpoint: POST /api/seller/orders/:id/confirm
    const sellerOrderConfirmMatch = pathname.match(/^\/api\/seller\/orders\/([^\/]+)\/confirm$/);
    if (sellerOrderConfirmMatch && req.method === 'POST') {
      const id = sellerOrderConfirmMatch[1];
      const ord = sellerOrders().find(order => idOf(order) === id);
      if (!ord || !['chua_xac_nhan', 'cho_xac_nhan', 'pending'].includes(ord.order_status || ord.tinh_trang_don_hang)) {
        return sendJson(res, 409, { success: false, message: 'Đơn hàng không còn ở trạng thái chờ xác nhận.' });
      }
      event(ord, 'confirmed', 'seller', { status: 'da_xac_nhan' });
      return sendJson(res, 200, {
        success: true,
        message: 'Xác nhận đơn hàng thành công',
        data: {
          order_id: id,
          ma_don_hang: id,
          order_status: 'da_xac_nhan',
          tinh_trang_don_hang: 'da_xac_nhan',
          total_price: ord ? ord.tong_tien : 220000,
          shipper_assigned: firebaseAuth ? null : {
            ma_shipper: 'SHIP_01',
            ten_shipper: 'Trần Văn Giao Hàng',
            sdt: '0987654321'
          }
        }
      });
    }

    // Rejection reasons endpoint: GET /api/seller/rejection-reasons
    if (pathname === '/api/seller/rejection-reasons') {
      return sendJson(res, 200, {
        success: true,
        reasons: [
          { code: 'OUT_OF_STOCK', label: 'Hết hàng', description: 'Một hoặc nhiều mặt hàng trong đơn đã hết' },
          { code: 'SHOP_CLOSED', label: 'Sạp đóng cửa', description: 'Sạp đã nghỉ bán hôm nay' },
          { code: 'CANNOT_DELIVER', label: 'Không kịp chuẩn bị', description: 'Khung giờ giao không phù hợp' },
          { code: 'OTHER', label: 'Lý do khác', description: 'Lý do cá nhân hoặc bất khả kháng' }
        ]
      });
    }

    // Reject order endpoint: POST /api/seller/orders/:id/reject
    const sellerOrderRejectMatch = pathname.match(/^\/api\/seller\/orders\/([^\/]+)\/reject$/);
    if (sellerOrderRejectMatch && req.method === 'POST') {
      const id = sellerOrderRejectMatch[1];
      const ord = sellerOrders().find(order => idOf(order) === id);
      if (!ord || !['chua_xac_nhan', 'cho_xac_nhan', 'pending'].includes(ord.order_status || ord.tinh_trang_don_hang)) {
        return sendJson(res, 409, { success: false, message: 'Đơn hàng không còn ở trạng thái chờ xác nhận.' });
      }
      const reasons = { OUT_OF_STOCK: 'Hết hàng', SHOP_CLOSED: 'Sạp đóng cửa',
        CANNOT_DELIVER: 'Không kịp chuẩn bị', OTHER: 'Lý do khác' };
      const note = typeof j.note === 'string' ? j.note.trim().slice(0, 200) : '';
      restoreReservedStock(ord);
      ord.cancelled_by = 'seller';
      event(ord, 'cancelled', 'seller', { status: 'da_huy', note: note || reasons[j.reason_code] || 'Người bán từ chối đơn' });
      return sendJson(res, 200, {
        success: true,
        message: 'Từ chối đơn hàng thành công',
        data: {
          order_id: id,
          ma_don_hang: id,
          order_status: 'da_huy',
          tinh_trang_don_hang: 'da_huy',
          ly_do_huy: j.reason_code || 'Hết hàng',
          can_hoan_tien: true
        }
      });
    }

    // Seller order detail: GET /api/seller/orders/:id
    const sellerOrderDetailMatch = pathname.match(/^\/api\/seller\/orders\/([^\/]+)$/);
    if (sellerOrderDetailMatch) {
      const id = sellerOrderDetailMatch[1];
      const ord = sellerOrders().find(order => idOf(order) === id);
      if (!ord) return sendJson(res, 404, { success: false, message: 'Không tìm thấy đơn hàng.' });
      if (req.method === 'GET') {
        return sendJson(res, 200, { success: true, data: firebaseAuth ? sellerOrder(ord, sellerStallId) : ord });
      }
      if (req.method === 'PUT') {
        return sendJson(res, 200, { success: true, message: 'Cập nhật trạng thái thành công' });
      }
    }

    // ─── SELLER PRODUCT CRUD ──────────────────────────────────────

    // GET /api/seller/products  OR  GET /api/seller/nguyen-lieu
    if ((pathname === '/api/seller/products' || pathname === '/api/seller/nguyen-lieu') && req.method === 'GET') {
      // Filter by category if query param provided
      const maNhom = q.ma_nhom_nguyen_lieu || q.category_id;
      let list = stallIngredients[sellerStallId] || [];
      if (maNhom) {
        list = list.filter(item => item.ma_nhom_nguyen_lieu === maNhom);
      }
      const page = parseInt(q.page || '1', 10);
      const limit = parseInt(q.limit || '12', 10);
      return sendJson(res, 200, {
        success: true,
        data: list.map(item => ({ ...item, ma_gian_hang: sellerStallId, stall_id: sellerStallId })),
        meta: { page, limit, total: list.length, hasNext: false }
      });
    }

    // POST /api/seller/products  — thêm sản phẩm mới
    if ((pathname === '/api/seller/products' || pathname === '/api/seller/nguyen-lieu') && req.method === 'POST') {
      const body = j;
      const maNL = user?.firebase_uid ? 'NL-' + randomUUID() : body.ma_nguyen_lieu || ('NL' + Date.now());
      // Tìm tên nguyên liệu từ danh sách ingredients gốc
      const baseIng = ingredients.find(i => i.ma_nguyen_lieu === body.ma_nguyen_lieu);
      const tenNL = baseIng ? baseIng.ten_nguyen_lieu : (body.ten_nguyen_lieu || maNL);
      const maNhomNL = baseIng ? baseIng.ma_nhom_nguyen_lieu : (body.ma_nhom_nguyen_lieu || 'CAT01');
      const tenNhom = baseIng ? baseIng.ten_nhom_nguyen_lieu : (body.ten_nhom_nguyen_lieu || '');
      const hinhAnh = body.hinh_anh || (baseIng ? baseIng.hinh_anh : 'https://images.unsplash.com/photo-1603048588665-791ca8aea617?w=400');
      const giaGoc = parseInt(body.gia_goc || 0, 10);
      const phanTram = parseInt(body.phan_tram_giam_gia || 0, 10);
      const giaCuoi = Math.round(giaGoc * (1 - phanTram / 100));
      const newItem = {
        ma_nguyen_lieu: maNL,
        ten_nguyen_lieu: tenNL,
        don_vi: body.don_vi_ban || 'Kg',
        don_vi_ban: body.don_vi_ban || 'Kg',
        ma_nhom_nguyen_lieu: maNhomNL,
        ten_nhom_nguyen_lieu: tenNhom,
        ma_gian_hang: sellerStallId, stall_id: sellerStallId,
        gia_goc: giaGoc,
        gia_cuoi: giaCuoi,
        so_luong_ban: parseInt(body.so_luong_ban || 0, 10),
        phan_tram_giam_gia: phanTram,
        hinh_anh: hinhAnh,
        mo_ta: typeof body.mo_ta === 'string' ? body.mo_ta.trim() : '',
        ngay_cap_nhat: new Date().toISOString().substring(0, 10),
        thoi_gian_bat_dau_giam: body.thoi_gian_bat_dau_giam || null,
        thoi_gian_ket_thuc_giam: body.thoi_gian_ket_thuc_giam || null,
      };
      if (user?.firebase_uid && !stalls.some(stall => stall.id === sellerStallId)) {
        stalls.push(sellerStall(user));
      }
      if (!stallIngredients[sellerStallId]) stallIngredients[sellerStallId] = [];
      stallIngredients[sellerStallId].push(newItem);
      // Also push to global ingredients so buyer side sees it
      ingredients.push(Object.assign({}, newItem, { id: maNL, so_gian_hang: 1 }));
      return sendJson(res, 201, { success: true, message: 'Thêm sản phẩm thành công', data: newItem });
    }

    // PATCH or PUT /api/seller/products/:id — cập nhật sản phẩm
    const sellerProductUpdateMatch = pathname.match(/^\/api\/seller\/products\/([^/]+)$/);
    if (sellerProductUpdateMatch && (req.method === 'PATCH' || req.method === 'PUT')) {
      const pid = sellerProductUpdateMatch[1];
      const body = j;
      const ghList = stallIngredients[sellerStallId] || [];
      const idx = ghList.findIndex(i => i.ma_nguyen_lieu === pid);
      if (idx !== -1) {
        const old = ghList[idx];
        const giaGoc = parseInt(body.gia_goc !== undefined ? body.gia_goc : old.gia_goc, 10);
        const phanTram = parseInt(body.phan_tram_giam_gia !== undefined ? body.phan_tram_giam_gia : old.phan_tram_giam_gia, 10);
        const giaCuoi = Math.round(giaGoc * (1 - phanTram / 100));
        const updated = Object.assign({}, old, {
          gia_goc: giaGoc,
          gia_cuoi: giaCuoi,
          so_luong_ban: parseInt(body.so_luong_ban !== undefined ? body.so_luong_ban : old.so_luong_ban, 10),
          don_vi_ban: body.don_vi_ban || old.don_vi_ban,
          don_vi: body.don_vi_ban || old.don_vi,
          phan_tram_giam_gia: phanTram,
          hinh_anh: body.hinh_anh || old.hinh_anh,
          ngay_cap_nhat: new Date().toISOString().substring(0, 10),
          thoi_gian_bat_dau_giam: body.thoi_gian_bat_dau_giam || old.thoi_gian_bat_dau_giam || null,
          thoi_gian_ket_thuc_giam: body.thoi_gian_ket_thuc_giam || old.thoi_gian_ket_thuc_giam || null,
        });
        stallIngredients[sellerStallId][idx] = updated;
        // Sync to global ingredients
        const gIdx = ingredients.findIndex(i => i.ma_nguyen_lieu === pid && (!firebaseAuth || i.ma_gian_hang === sellerStallId));
        if (gIdx !== -1) {
          ingredients[gIdx] = Object.assign({}, ingredients[gIdx], updated);
        }
        return sendJson(res, 200, { success: true, message: 'Cập nhật thành công', data: updated });
      }
      return sendJson(res, 200, { success: true, message: 'Cập nhật thành công (not found, ignored)' });
    }

    // DELETE /api/seller/products/:id
    const sellerProductDeleteMatch = pathname.match(/^\/api\/seller\/products\/([^/]+)$/);
    if (sellerProductDeleteMatch && req.method === 'DELETE') {
      const pid = sellerProductDeleteMatch[1];
      if (stallIngredients[sellerStallId]) {
        stallIngredients[sellerStallId] = stallIngredients[sellerStallId].filter(i => i.ma_nguyen_lieu !== pid);
      }
      const gIdx = ingredients.findIndex(i => i.ma_nguyen_lieu === pid && (!firebaseAuth || i.ma_gian_hang === sellerStallId));
      if (gIdx !== -1) ingredients.splice(gIdx, 1);
      return sendJson(res, 200, { success: true, message: 'Xóa sản phẩm thành công' });
    }

    // ─── SELLER LEGACY nguyen-lieu CRUD (fallback) ────────────────
    if (pathname.startsWith('/api/seller/nguyen-lieu') && req.method === 'POST') {
      return sendJson(res, 201, { success: true, message: 'Thêm nguyên liệu thành công' });
    }

    if (pathname.startsWith('/api/seller/nguyen-lieu') && req.method === 'PUT') {
      return sendJson(res, 200, { success: true, message: 'Cập nhật nguyên liệu thành công' });
    }

    if (pathname.startsWith('/api/seller/nguyen-lieu') && req.method === 'DELETE') {
      return sendJson(res, 200, { success: true, message: 'Xóa nguyên liệu thành công' });
    }

    // ─── UPLOAD IMAGES ────────────────────────────────────────────
    if (pathname === '/api/upload/multiple' && req.method === 'POST') {
      const mockUrls = [
        'https://images.unsplash.com/photo-1603048588665-791ca8aea617?w=400',
        'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=400',
        'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400',
        'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=400',
      ];
      const randomUrl = mockUrls[Math.floor(Math.random() * mockUrls.length)];
      return sendJson(res, 200, {
        success: true,
        data: { urls: [randomUrl], url: randomUrl }
      });
    }

    if (pathname === '/api/seller/nhom-nguyen-lieu') {
      return sendJson(res, 200, { success: true, data: categories, meta: meta(categories) });
    }

    if (pathname === '/api/seller/revenue') {
      const fromDateStr = q.from_date || '2026-10-18';
      const toDateStr = q.to_date || '2026-10-24';
      
      const start = new Date(fromDateStr);
      const end = new Date(toDateStr);
      const current = new Date(start);

      const days = [];
      const sampleDailyAmounts = [450000, 320000, 680000, 510000, 890000, 620000, 750000];
      let dayIdx = 0;
      let calculatedTotal = 0;

      while (current <= end && days.length < 32) {
        const dateStr = current.toISOString().substring(0, 10);
        // Kiểm tra xem ngày này có đơn hàng thực tế không
        const dayOrders = sellerOrders().filter(o => o.order_status !== 'da_huy' && (o.ngay_tao || '').startsWith(dateStr));
        const daySum = dayOrders.reduce((sum, order) => sum + (firebaseAuth ? sellerOrder(order, sellerStallId).tong_tien : order.tong_tien || 0), 0);
        const revenue = firebaseAuth ? daySum : (daySum || sampleDailyAmounts[dayIdx % sampleDailyAmounts.length]);

        days.push({
          ngay: dateStr,
          doanh_thu: revenue,
          so_don_hang: firebaseAuth ? dayOrders.length : dayOrders.length || Math.max(1, Math.floor(revenue / 200000))
        });

        calculatedTotal += revenue;
        current.setDate(current.getDate() + 1);
        dayIdx++;
      }

      if (days.length === 0) {
        const todayKey = new Date().toISOString().substring(0, 10);
        days.push({ ngay: todayKey, doanh_thu: firebaseAuth ? 0 : 1250000, so_don_hang: firebaseAuth ? 0 : 5 });
        calculatedTotal = days[0].doanh_thu;
      }

      return sendJson(res, 200, {
        success: true,
        stall_id: sellerStallId,
        tong_doanh_thu: calculatedTotal,
        chi_tiet: days,
        data: {
          tong_doanh_thu: calculatedTotal,
          today: days[days.length - 1].doanh_thu,
          this_week: calculatedTotal,
          this_month: calculatedTotal * 3,
          total_orders: sellerOrders().length,
          chi_tiet: days
        }
      });
    }

    if (pathname === '/api/seller/stall/status' && req.method === 'PATCH') {
      const stall = sellerStall(user) || (!firebaseAuth ? stalls[0] : null);
      if (!stall || !['mo_cua', 'dong_cua'].includes(j.status)) {
        return sendJson(res, 400, { success: false, message: 'Trạng thái gian hàng không hợp lệ' });
      }
      if (!stalls.some(item => item.id === stall.id)) stalls.push(stall);
      setStallStatus(stall, j.status === 'mo_cua' ? 'dang_mo_cua' : 'tam_nghi');
      return sendJson(res, 200, { success: true, message: 'Cập nhật trạng thái gian hàng thành công' });
    }

    if (pathname === '/api/seller/stall' || pathname === '/api/seller/gian-hang') {
      return sendJson(res, 200, { success: true, data: sellerStall(user) || (!firebaseAuth ? stalls[0] : null) });
    }

    if (pathname.startsWith('/api/seller/nguyen-lieu') && req.method === 'POST') {
      return sendJson(res, 201, { success: true, message: 'Thêm nguyên liệu thành công' });
    }

    if (pathname.startsWith('/api/seller/nguyen-lieu') && req.method === 'PUT') {
      return sendJson(res, 200, { success: true, message: 'Cập nhật nguyên liệu thành công' });
    }

    if (pathname.startsWith('/api/seller/nguyen-lieu') && req.method === 'DELETE') {
      return sendJson(res, 200, { success: true, message: 'Xóa nguyên liệu thành công' });
    }

    if (pathname === '/api/seller/nhom-nguyen-lieu') {
      return sendJson(res, 200, { data: categories, meta: meta(categories) });
    }

    if (pathname === '/api/seller/reviews') {
      return sendJson(res, 200, {
        data: [
          { ma_danh_gia: 'DG001', ten_nguoi_mua: 'Nguyễn Văn A', noi_dung: 'Thịt tươi ngon lắm!', so_sao: 5, ngay_tao: '2026-10-20' },
          { ma_danh_gia: 'DG002', ten_nguoi_mua: 'Trần Thị B', noi_dung: 'Giao hàng nhanh, đóng gói cẩn thận', so_sao: 4, ngay_tao: '2026-10-18' }
        ],
        meta: { page: 1, limit: 10, total: 2, hasNext: false }
      });
    }

    if (pathname.startsWith('/api/market-manager/')) {
      return marketManager.handle(req, res, pathname, q, j, firebaseAuth);
    }

    // ─── SEARCH ──────────────────────────────────────────────────
    if (pathname === '/api/search' || pathname === '/api/buyer/search') {
      const keyword = plainText(q.q || q.keyword || q.search || '');
      const ingResults = ingredients.filter(i => plainText(i.ten_nguyen_lieu).includes(keyword));
      const stallResults = stalls.filter(s => plainText(s.ten_gian_hang).includes(keyword));
      const dishResults = monAnList.filter(d => plainText(d.ten_mon_an).includes(keyword));
      return sendJson(res, 200, {
        success: true,
        data: { ingredients: ingResults, stalls: stallResults, dishes: dishResults },
        nguyen_lieu: ingResults,
        gian_hang: stallResults
      });
    }

    if (pathname === '/api/chat/chat' && req.method === 'POST') {
      return demoChat(res, j);
    }

    // ─── USER PROFILE ────────────────────────────────────────────
    if (pathname === '/api/auth/profile' || pathname === '/api/user/profile') {
      let profile = user;
      if (req.method === 'PUT' || req.method === 'PATCH') {
        const fields = [
          ['user_name', 'ten_nguoi_dung'], ['phone', 'sdt'], ['address', 'dia_chi'],
          ['gender', 'gioi_tinh'], ['bank_account', 'so_tai_khoan'], ['bank_name', 'ngan_hang'],
          ['weight', 'can_nang'], ['height', 'chieu_cao'],
        ];
        const updates = {};
        for (const [field, alias] of fields) {
          if (['string', 'number'].includes(typeof j[field])) updates[field] = updates[alias] = j[field];
        }
        if (profile.firebase_uid && Object.keys(updates).length) profile = await firebaseAuth.updateProfile(profile, updates);
        else Object.assign(profile, updates);
        return sendJson(res, 200, { success: true, message: 'Cập nhật hồ sơ thành công', data: profile });
      }
      return sendJson(res, 200, { success: true, data: profile });
    }

    // ─── CATCH-ALL ───────────────────────────────────────────────
    console.log(`  ⚠️  [UNMATCHED] ${req.method} ${pathname}`);
    return sendJson(res, 200, { success: true, data: [], message: 'OK (mock fallback)' });
  }
});

async function start() {
  const loaded = await commerce.load(cloudStorage ? process.env.DNGO_IMPORT_STATE_FILE : undefined);
  refreshSavedIngredientPhotos();
  for (const category of categories) {
    category.so_nguyen_lieu = ingredients.filter(item => item.category_id === category.category_id).length;
  }
  for (const stall of stalls) stall.so_san_pham = (stallIngredients[stall.ma_gian_hang] || []).length;
  shipper.seedDemo();
  for (const order of orders) ensureHistory(order);
  if (storageName === 'firebase' && !loaded) await commerce.initialize();
  server.listen(PORT, HOST, () => {
    console.log('\n🚀 ═══════════════════════════════════════════');
    console.log(`   DNGO Local Mock Backend chạy tại port ${PORT}`);
    console.log(`   http://localhost:${PORT}/api`);
    console.log('═══════════════════════════════════════════\n');
    console.log('📋 Tài khoản demo:');
    console.log('   nguoimua / (bất kỳ mật khẩu) → Người mua');
    console.log('   nguoiban / (bất kỳ mật khẩu) → Người bán');
    console.log('   admin    / demo123 → Quản lý chợ');
    console.log('   shipper  / demo123 → Giao hàng\n');
  });
}

start().catch(error => {
  console.error('DNGO: không thể khởi động backend:', error.message);
  process.exitCode = 1;
});
