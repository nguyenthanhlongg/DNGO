# DNGO – Đi Chợ Online

Ứng dụng Flutter cho người mua, người bán, quản lý chợ và shipper. Backend Node.js cung cấp REST API cho danh mục, giỏ hàng, đơn hàng, tồn kho và giao hàng.

## Chạy demo trên máy

Yêu cầu Flutter SDK và Node.js 22 trở lên. Chạy hai lệnh trong hai cửa sổ terminal.

```sh
DNGO_HOST=127.0.0.1 DNGO_PORT=8002 node mock_server.js
```

```sh
flutter pub get
flutter run -d chrome --web-port=8082 --dart-define=BASE_URL=http://127.0.0.1:8002/api
```

Dùng mật khẩu demo `demo123` với các tài khoản `nguoimua`, `nguoiban`, `admin` và `shipper`. Demo có thể lưu cục bộ trong `.dngo-data/`. Đặt `DNGO_STATE_FILE=:memory:` để chạy với dữ liệu tạm.

## Kiến trúc

```text
Flutter Screen / Cubit
    → Use cases (domain)
    → Repository interfaces (domain)
    ← Repository implementations (data)
    → REST API services → Node.js → Supabase PostgreSQL
```

- [`lib/feature/commerce/domain`](lib/feature/commerce/domain) định nghĩa giỏ hàng, lựa chọn mua, kết quả thanh toán, các use case và interface cho giỏ hàng, đơn của người mua và đơn của người bán.
- [`lib/feature/commerce/data`](lib/feature/commerce/data) triển khai repository. Lớp này chuyển payload REST sang dữ liệu dùng trong ứng dụng và tải ảnh nguyên liệu thiếu trong giỏ.
- [`lib/feature/login`](lib/feature/login) áp dụng cùng cấu trúc cho đăng nhập và đăng xuất. [GetIt](lib/core/dependency/injection.dart) nối interface với implementation tại lúc khởi tạo.
- Thanh toán gọi use case khi tạo đơn. VNPay, định vị, các màn quản lý chợ và giao hàng tiếp tục dùng dịch vụ hiện có.

## Dùng cơ sở dữ liệu Supabase

1. Tạo project Supabase cho DNGO. Mở SQL Editor, chạy [migration Commerce](supabase/migrations/202612100001_commerce.sql) một lần, hoặc áp dụng migration bằng CLI.
2. Sao chép `.env.example` thành `.env`, điền Project URL và Secret Key của Supabase trong file `.env` trên máy chạy Node.js. Có thể dùng `SUPABASE_SERVICE_ROLE_KEY` nếu project đang dùng khóa JWT cũ. File `.env` đã nằm trong `.gitignore`.
3. Chạy backend bằng `node --env-file=.env mock_server.js`. Gọi `/health` trên cổng 8002 để kiểm tra phản hồi có `"storage":"supabase"`, sau đó chạy Flutter như trên.

Supabase lưu đơn hàng, giỏ hàng, nguyên liệu và tồn kho trong các bảng riêng. Dữ liệu người giao hàng liên quan đến đơn được lưu cùng metadata giao dịch. Checkout ghi đơn, cập nhật giỏ và tồn kho trong một giao dịch PostgreSQL. Ứng dụng Flutter tiếp tục gọi Node.js. RLS và quyền truy cập SQL giới hạn các bảng và RPC cho vai trò máy chủ. [Tài liệu về khóa máy chủ và RLS](https://supabase.com/docs/guides/database/postgres/row-level-security)

Muốn chuyển dữ liệu demo từ file JSON, đặt `DNGO_IMPORT_STATE_FILE` thành đường dẫn file cũ trước lần chạy đầu tiên. Backend chỉ đọc file đó khi mã bộ dữ liệu `DNGO_SUPABASE_STATE_ID` chưa có bản ghi trên Supabase. Mỗi bộ dữ liệu demo nên có một tiến trình Node.js phục vụ. Nếu hai tiến trình ghi cùng lúc, cơ sở dữ liệu từ chối bản ghi dùng revision cũ và tiến trình bị từ chối tải lại trạng thái.

Backend vẫn dùng tài khoản, phân quyền và dữ liệu nghiệp vụ demo. Có thể dùng Supabase ở chế độ demo, còn xác thực Supabase Auth và việc triển khai backend công khai là các hạng mục riêng.

## Kiểm thử

```sh
flutter test
node --test test/mock_commerce_integration.cjs
```

Để chạy cùng migration PostgreSQL và kiểm thử quyền SQL, rollback, mất phản hồi sau khi ghi và khởi động lại, cài PGlite trong thư mục tạm. Bài kiểm thử dùng PostgreSQL cục bộ và mô phỏng lớp HTTP của Supabase.

```sh
dngo_test_dir="$(mktemp -d)"
npm install --prefix "$dngo_test_dir" @electric-sql/pglite
DNGO_PGLITE_PATH="$dngo_test_dir/node_modules/@electric-sql/pglite" node --test test/supabase_commerce_integration.cjs
```
