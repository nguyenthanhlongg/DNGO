# DNGO – Đi Chợ Online

Ứng dụng Flutter cho người mua, người bán, quản lý chợ và shipper. Backend Node.js cung cấp REST API cho danh mục, giỏ hàng, đơn hàng, tồn kho và giao hàng. Dữ liệu giao dịch trên cloud được lưu trong Firebase Cloud Firestore.

## Chạy demo trên máy

Yêu cầu Flutter SDK và Node.js 22.9 trở lên. Chạy hai nhóm lệnh trong hai cửa sổ terminal. `npm start` đọc cấu hình backend từ `.env` nếu có. Bản sao mới từ GitHub cần được cấu hình Firebase để dùng dữ liệu cloud.

```sh
npm ci
DNGO_HOST=127.0.0.1 DNGO_PORT=8002 npm start
```

```sh
flutter pub get
flutter run -d chrome --web-port=8082 --dart-define=BASE_URL=http://127.0.0.1:8002/api
```

Dùng mật khẩu demo `demo123` với các tài khoản `nguoimua`, `nguoiban`, `admin` và `shipper`. Demo có thể lưu cục bộ trong `.dngo-data/`. Đặt `DNGO_STATE_FILE=:memory:` để chạy với dữ liệu tạm.

## Dùng chung dữ liệu trên nhiều thiết bị

Mở [DNGO trên web](https://dngo-vku-261210.web.app) trên hai thiết bị và đăng nhập bằng cùng email. Khi bạn thêm một nguyên liệu vào giỏ trên thiết bị thứ nhất, mở lại hoặc làm mới giỏ trên thiết bị thứ hai để xem thay đổi.

Bản Flutter mặc định sử dụng `https://dngo-vku-api.onrender.com/api`. Cả bốn vai trò đăng nhập bằng email Firebase trên điện thoại hoặc web. Backend Render Free dùng bộ dữ liệu Firestore hiện tại của DNGO. Khi backend vừa thức dậy, yêu cầu đầu tiên có thể cần thử lại. Các tài khoản mẫu dành cho chế độ chạy cục bộ.

Cho các thiết bị kết nối đến **một backend DNGO**. Đặt `BASE_URL` khi chạy hoặc build Flutter thành địa chỉ API mà các thiết bị truy cập được, có đuôi `/api`. Địa chỉ `localhost` và `127.0.0.1` luôn trỏ về thiết bị đang mở ứng dụng.

Kiểm tra đường dẫn `/health` của backend từ thiết bị thứ hai. Khi dùng Firebase, cả `storage` và `auth` phải có giá trị `firebase`. Đăng nhập cùng tài khoản email trên hai thiết bị rồi mở lại giỏ hàng hoặc đơn hàng để tải dữ liệu mới. Mỗi tài khoản người mua có giỏ và lịch sử đơn riêng. Lịch sử tìm kiếm được lưu trên từng thiết bị.

### Tài khoản quản lý chợ và shipper

Người quản trị cấp quyền cho tài khoản DNGO đã đăng ký. Xác nhận UID của người nhận trong Firebase Authentication rồi mở tài liệu `dngo_users/<UID>` trong Firestore. Đặt cả `role` và `vai_tro` thành `shipper` cho người giao hàng. Đối với quản lý Chợ Bến Thành, đặt hai trường thành `quan_ly_cho` và thêm trường chuỗi `ma_cho` bằng `C01`. Người dùng đăng nhập lại để ứng dụng mở đúng giao diện.

Quản lý cùng chợ dùng chung danh sách tiểu thương, sơ đồ, trạng thái gian hàng, nhật ký và biên lai thu thuế. Shipper dùng cùng tài khoản trên hai thiết bị sẽ thấy cùng chợ đã chọn, đơn đã nhận, tiến độ lấy hàng và các lần ghi nhận nộp COD. Khi người bán xác nhận đơn, các shipper tại chợ có thể thấy đơn còn trống. Sau khi một người nhận, chỉ tài khoản đó có thể cập nhật giao hàng và COD. Mở lại màn hình hoặc làm mới để lấy dữ liệu vừa lưu.

## Kiến trúc

```text
Flutter Screen / Cubit
    → Use cases (domain)
    → Repository interfaces (domain)
    ← Repository implementations (data)
    → REST API services → Node.js → Firebase Cloud Firestore
```

- [`lib/feature/commerce/domain`](lib/feature/commerce/domain) định nghĩa giỏ hàng, lựa chọn mua, kết quả thanh toán, các use case và interface cho giỏ hàng, đơn của người mua và đơn của người bán.
- [`lib/feature/commerce/data`](lib/feature/commerce/data) triển khai repository. Lớp này chuyển payload REST sang dữ liệu dùng trong ứng dụng và tải ảnh nguyên liệu thiếu trong giỏ.
- [`lib/feature/login`](lib/feature/login) áp dụng cùng cấu trúc cho đăng nhập và đăng xuất. [GetIt](lib/core/dependency/injection.dart) nối interface với implementation tại lúc khởi tạo.
- Thanh toán gọi use case khi tạo đơn. VNPay, định vị, các màn quản lý chợ và giao hàng tiếp tục dùng dịch vụ hiện có.

## Dùng Firebase Cloud Firestore

1. Dùng một project Firebase với cơ sở dữ liệu Cloud Firestore **Standard** mặc định. Với project dùng gói Spark, cơ sở dữ liệu mặc định có hạn mức miễn phí. [Hạn mức Firestore](https://firebase.google.com/docs/firestore/pricing)
2. Cấu hình thông tin xác thực máy chủ theo hướng dẫn [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup). Trên máy phát triển, có thể đăng nhập bằng `gcloud auth application-default login`. Nếu dùng file xác thực riêng, đặt đường dẫn của file qua biến `GOOGLE_APPLICATION_CREDENTIALS`.
3. Chạy `npm ci`. Sao chép `.env.example` thành `.env` và đặt `FIREBASE_PROJECT_ID` theo project của bạn. Khởi động backend bằng `node --env-file=.env mock_server.js`, rồi kiểm tra `/health` trả về `"storage":"firebase"`.

Node.js truy cập Firestore bằng **Firebase Admin SDK**. Flutter tiếp tục gọi REST API của Node.js. [Firestore Security Rules](firestore.rules) từ chối truy cập trực tiếp từ client. Để áp dụng rules và cấu hình chỉ mục, dùng `firebase deploy --only firestore --project PROJECT_ID`.

Đơn hàng, giỏ hàng, nguyên liệu và tồn kho nằm trong các bộ sưu tập con của `dngo_commerce/demo`. Checkout ghi đơn, cập nhật giỏ và tồn kho trong một giao dịch Firestore. Mỗi lần ghi có mã revision để phát hiện tiến trình khác đã cập nhật dữ liệu.

Backend vẫn hỗ trợ đọc và chuyển dữ liệu từ bản demo cũ. `DNGO_STORAGE=json` dùng file cục bộ. `DNGO_STORAGE=supabase` dùng cấu hình Supabase cũ với `SUPABASE_URL` và `SUPABASE_SECRET_KEY`. Để nhập một bản dữ liệu JSON cũ vào Firestore, đặt `DNGO_IMPORT_STATE_FILE` trước lần chạy đầu tiên của bộ dữ liệu. Backend chỉ nhập nếu `DNGO_FIREBASE_STATE_ID` chưa tồn tại.

## Đăng ký và đăng nhập bằng Firebase Authentication

Bật **Email/Password** trong Authentication của project Firebase. Trong **Project settings**, đăng ký một ứng dụng Web và lấy giá trị `apiKey` của ứng dụng. Thêm các biến dưới đây vào `.env` trên máy chạy backend.

```dotenv
DNGO_AUTH=firebase
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_WEB_API_KEY=your-firebase-web-api-key
```

Chạy backend bằng `node --env-file=.env mock_server.js`. Người mua và người bán đăng ký bằng email và mật khẩu. Node.js xác minh phiên Firebase và đọc vai trò từ hồ sơ `dngo_users/{uid}` trong Cloud Firestore. Giỏ hàng và đơn hàng gắn với UID Firebase.

Đặt `DNGO_ENABLE_DEMO_AUTH=1` để tiếp tục dùng các tài khoản demo qua localhost. Đăng ký bằng email sẽ tạo một UID mới trong Firebase.

## Kiểm thử

```sh
flutter test
npm test
```

Để kiểm tra ghi đơn, khởi động lại, ngăn ghi đè và quy tắc truy cập trong Firestore Emulator, chạy lệnh sau với Firebase CLI.

```sh
firebase emulators:exec --only auth,firestore --project demo-dngo "npm test"
```

Để chạy cùng migration PostgreSQL và kiểm thử quyền SQL, rollback, mất phản hồi sau khi ghi và khởi động lại, cài PGlite trong thư mục tạm. Bài kiểm thử dùng PostgreSQL cục bộ và mô phỏng lớp HTTP của Supabase.

```sh
dngo_test_dir="$(mktemp -d)"
npm install --prefix "$dngo_test_dir" @electric-sql/pglite
DNGO_PGLITE_PATH="$dngo_test_dir/node_modules/@electric-sql/pglite" node --test test/supabase_commerce_integration.cjs
```
