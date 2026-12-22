# Lab F8 – Dữ liệu từ xa và quản lý trạng thái

Trịnh Thanh Toàn – 221A010953 – INT421104.

## Thiết kế

- `models/bai_viet.dart`: bài viết và tác giả; xử lý kiểu JSON không như mong đợi.
- `data/dich_vu_api.dart`: HTTP Client, URL có queryParameters, timeout 15 giây, UTF-8 và lỗi riêng cho mất mạng, timeout, 404, 5xx.
- `state/kho_bai_viet.dart`: ChangeNotifier giữ bốn trạng thái, lọc tại máy, chặn tải chồng, giữ danh sách khi làm mới thất bại và không notify sau dispose.
- `data/bo_nho_dem.dart`: một bản sao SQLite kèm thời điểm lưu; đọc khi mạng lỗi và kho chưa có dữ liệu. Lỗi cache không chặn kết quả mạng.
- `main.dart`: ListenableBuilder chỉ bọc body, RefreshIndicator cả khi rỗng, Future tác giả tạo trong initState. Client được đóng khi màn hình/kho bị hủy.

Phần nâng cao: cache ngoại tuyến bằng sqflite. Dữ liệu ngoại tuyến có nhãn thời điểm lưu; dữ liệu tác giả cần mạng và có thông báo lỗi riêng.

## Kết quả thực tế – 23/12/2026

Analyzer không lỗi. 16 unit test và 1 widget test đạt, gồm các ca mới về UTF-8 hỏng, cache rỗng, refresh một kết quả rỗng thất bại và SnackBar sau cử chỉ kéo. Xem `ra_soat_build_2026-12-23.txt`. Integration ban đầu đạt 1/1 với API thật, tìm kiếm, chi tiết tác giả và đọc cache SQLite qua kho mới khi HTTP Client ném SocketException; kết quả chạy lại bản sửa được ghi riêng trong `RA_SOAT_2026-12-23.md`.

APK release đã build, cài và mở trên máy ảo. Danh sách trả bài #1 và trang chi tiết trả tác giả Leanne Graham / Sincere@april.biz. Ảnh thật trong `minh_chung/`. INTERNET nằm trong manifest chính. APK hiện ký bằng khóa debug theo cấu hình Flutter, dùng cho bài thực hành; chưa cấu hình khóa phát hành riêng cho F8.

| # | Ca theo đề | Kết quả đã xác nhận |
|---|---|---|
| 1 | Mở với mạng tốt | Đạt trên integration và APK release thực tế |
| 2 | Máy bay trước mở app | Chưa bật chế độ máy bay thật; SocketException và fallback cache đã có test |
| 3 | Thử lại sau bật mạng | Unit test xác nhận chuyển lỗi → tải thành công; chưa thao tác máy bay thật |
| 4 | Kéo làm mới | Widget test kéo trên danh sách rỗng, lần tải lại lỗi 500 vẫn giữ trạng thái rỗng và hiện SnackBar; chưa thao tác trên APK release |
| 5 | Làm mới mất mạng | Unit test xác nhận giữ dữ liệu và thông điệp 500; chưa thử ngắt mạng thật giữa yêu cầu |
| 6 | Lọc tại máy | Đạt integration; unit test xác nhận không thêm lời gọi HTTP |
| 7 | Chi tiết gọi API tác giả | Đạt integration và release thực tế |
| 8 | Back khi đang tải tác giả | FutureBuilder và client có dispose; chưa xác nhận thao tác này trên máy ảo |
| 9 | UTF-8 / dữ liệu sai kiểu | Đạt unit test với tiếng Việt và trường JSON khác kiểu |
| 10 | Release lặp ca 1–7 | Đã xác nhận ca 1 và 7 trên release; chưa xác nhận đủ 1–7 |

Chưa có video demo hoặc báo cáo Word/PDF. Các dòng chưa thử không được hiểu là đã đạt.

## Chạy lại

```powershell
flutter pub get
flutter analyze
flutter test
flutter test integration_test/app_test.dart -d emulator-5554
flutter build apk --release
```

APK tại `build/app/outputs/flutter-apk/app-release.apk`. Integration test dùng mạng thật và ghi cache bài viết của chính F8, không dùng CSDL F7.
