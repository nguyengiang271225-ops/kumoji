# Kumoji: backend + phần Flutter đã sửa

## 1\. Chạy backend

Cần Node.js 18 trở lên.

&#x20;   cd backend
npm install
npm start          # http://localhost:3000   (kiểm tra: http://localhost:3000/health)



File CSDL `kumoji.db` tự được tạo ở thư mục backend lần chạy đầu. Muốn đổi khóa ký JWT:
`set JWT\\\_SECRET=chuoi-bi-mat` (Windows CMD) trước khi `npm start`.

## 2\. Chép file Flutter vào dự án app\_japan (E:\\HocFlutter\\app\_japan)

Chép đè, giữ nguyên đường dẫn:

&#x20;   flutter/pubspec.yaml                          -> pubspec.yaml
flutter/lib/services/api\_client.dart          -> lib/services/api\_client.dart   (MỚI)
flutter/lib/services/dich\_vu\_tai\_khoan.dart   -> lib/services/dich\_vu\_tai\_khoan.dart
flutter/lib/services/kho\_tu\_ca\_nhan.dart      -> lib/services/kho\_tu\_ca\_nhan.dart
flutter/lib/services/kho\_luu\_tru.dart         -> lib/services/kho\_luu\_tru.dart
flutter/lib/models/tai\_khoan.dart             -> lib/models/tai\_khoan.dart



Sau đó chạy `flutter pub get` rồi `flutter run -d chrome`. Các màn hình không phải sửa.

## 3\. Thử API bằng curl (hoặc Postman) để chụp ảnh đưa vào báo cáo

&#x20;   curl -X POST http://localhost:3000/auth/register -H "Content-Type: application/json" -d "{\\"email\\":\\"a@gmail.com\\",\\"password\\":\\"123456\\",\\"fullName\\":\\"An\\"}"
curl -X POST http://localhost:3000/auth/login    -H "Content-Type: application/json" -d "{\\"email\\":\\"a@gmail.com\\",\\"password\\":\\"123456\\"}"
curl http://localhost:3000/personal-words                       (không token => 401)
curl http://localhost:3000/personal-words -H "Authorization: Bearer <TOKEN>"
curl -X POST http://localhost:3000/personal-words -H "Authorization: Bearer <TOKEN>" -H "Content-Type: application/json" -d "{\\"kana\\":\\"ねこ\\",\\"meaning\\":\\"Con mèo\\"}"
curl -X POST http://localhost:3000/quiz-results -H "Authorization: Bearer <TOKEN>" -H "Content-Type: application/json" -d "{\\"quizSet\\":\\"Từ vựng N5\\",\\"score\\":8,\\"total\\":10}"



Ca kiểm thử quyền nên chụp: đăng ký 2 tài khoản A và B, A thêm từ, B gọi `PUT/DELETE /personal-words/<id của A>` => 404.

## Bảng API

|Phương thức|Đường dẫn|Token|Mã trả về|
|-|-|-|-|
|POST|/auth/register|không|201, 400, 409|
|POST|/auth/login|không|200, 401|
|GET|/auth/me|có|200, 401|
|GET|/personal-words|có|200, 401|
|POST|/personal-words|có|201, 400, 401, 409|
|PUT|/personal-words/:id|có|200, 400, 401, 404, 409|
|DELETE|/personal-words/:id|có|204, 401, 404|
|POST|/quiz-results|có|201, 400, 401|
|GET|/quiz-results|có|200, 401|



