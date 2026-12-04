# Kumoji – Ứng dụng học tiếng Nhật

Kumoji là ứng dụng học tiếng Nhật dành cho người Việt mới bắt đầu, hướng tới kỳ thi JLPT N5. Ứng dụng gồm phần giao diện viết bằng Flutter và phần máy chủ REST API viết bằng Node.js. Dự án được thực hiện cho môn Lập trình di động, lớp học phần J05, Học viện Ngân hàng.

## Chức năng chính

- Học từ vựng N5 có phát âm, tìm kiếm, lọc, đánh dấu yêu thích và ôn tập bằng flashcard.
- Học bài theo chương và luyện thi theo bộ đề, có giải thích và nhận xét kết quả.
- Thống kê điểm kinh nghiệm, chuỗi ngày học, cấp bậc và danh hiệu.
- Đăng ký, đăng nhập bằng JWT; mỗi tài khoản có danh sách "Từ của tôi" riêng.
- Lưu kết quả luyện thi lên máy chủ khi đã đăng nhập; nếu mất mạng thì kết quả vẫn được giữ trên máy.
- Thẻ nhắc học trên Trang chủ khi sắp mất chuỗi ngày học.

## Công nghệ

| Thành phần | Công nghệ |
|---|---|
| Ứng dụng | Flutter / Dart |
| Máy chủ | Node.js 22.5 trở lên, Express 4 |
| Cơ sở dữ liệu | SQLite (module `node:sqlite` có sẵn trong Node.js) |
| Xác thực | JWT (`jsonwebtoken`) và `bcryptjs` |
| Lưu phiên | `flutter_secure_storage`, `shared_preferences` |

## Cấu trúc thư mục

```
lib/              Mã nguồn ứng dụng Flutter (models, screens, services, widgets)
test/             Bộ test Flutter
kumoji_backend/   Máy chủ REST API
  src/            Mã nguồn (db.js, server.js, routes/, middleware/)
  test/           Bộ test API
```

## Hướng dẫn chạy

### 1. Chạy máy chủ

Yêu cầu Node.js từ phiên bản 22.5 trở lên.

```
cd kumoji_backend
npm install
npm start
```

Máy chủ chạy tại `http://localhost:3000`. File cơ sở dữ liệu `kumoji.db` được tạo tự động ở lần chạy đầu tiên.

Muốn đổi khóa ký JWT, đặt biến môi trường trước khi chạy (Windows CMD):

```
set JWT_SECRET=chuoi-bi-mat-cua-ban
npm start
```

### 2. Chạy ứng dụng Flutter

Từ thư mục gốc của dự án:

```
flutter pub get
flutter run -d chrome
```

Ứng dụng gọi API tại `http://localhost:3000`, nên cần bật máy chủ trước.

### 3. Chạy kiểm thử

```
cd kumoji_backend
npm test
```

```
flutter test
```

Kết quả được ghi lại trong báo cáo: 20/20 test API và 18/18 test Flutter đạt.

## Các API chính

| Phương thức | Đường dẫn | Cần token | Mô tả |
|---|---|---|---|
| GET | `/health` | Không | Kiểm tra máy chủ |
| POST | `/auth/register` | Không | Đăng ký tài khoản |
| POST | `/auth/login` | Không | Đăng nhập, trả về JWT |
| GET | `/auth/me` | Có | Thông tin người dùng hiện tại |
| GET | `/personal-words` | Có | Danh sách từ cá nhân |
| POST | `/personal-words` | Có | Thêm từ |
| PUT | `/personal-words/:id` | Có | Sửa từ |
| DELETE | `/personal-words/:id` | Có | Xóa từ |
| GET | `/quiz-results` | Có | Danh sách kết quả luyện thi |
| POST | `/quiz-results` | Có | Lưu kết quả luyện thi |

Token được gửi kèm trong header `Authorization: Bearer <token>`. Mỗi người dùng chỉ thao tác được trên dữ liệu của chính mình; nếu gọi vào dữ liệu của người khác, máy chủ trả về mã 404.

Ví dụ đăng ký và đăng nhập bằng curl:

```
curl -X POST http://localhost:3000/auth/register -H "Content-Type: application/json" -d "{\"email\":\"a@gmail.com\",\"password\":\"123456\",\"fullName\":\"An\"}"

curl -X POST http://localhost:3000/auth/login -H "Content-Type: application/json" -d "{\"email\":\"a@gmail.com\",\"password\":\"123456\"}"
```

## Hạn chế hiện tại

- Dữ liệu yêu thích, ôn tập, điểm kinh nghiệm và ngày học mới chỉ lưu trên thiết bị.
- JWT chưa có cơ chế thu hồi.
- Máy chủ mới chạy cục bộ, chưa triển khai công khai.

## Nhóm thực hiện

Nhóm 4, lớp học phần J05:

- Nguyễn Hương Giang
- Lương Đức Mạnh
