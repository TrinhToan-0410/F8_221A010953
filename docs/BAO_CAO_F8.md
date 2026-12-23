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

Analyzer không lỗi. **18/18 test đạt: 16 unit và 2 widget**, gồm UTF-8 hỏng, cache rỗng, refresh rỗng thất bại, SnackBar sau cử chỉ kéo và Back trước khi Future tác giả hoàn tất. Xem [log bổ sung](bo_sung_test_2026-12-23.txt). Integration ban đầu đạt 1/1 với API thật, tìm kiếm, chi tiết tác giả và đọc cache SQLite qua kho mới khi HTTP Client ném SocketException; lịch sử chạy được giữ trong `RA_SOAT_2026-12-23.md`.

APK release đã build, cài và mở trên máy ảo. Danh sách trả bài #1 và trang chi tiết trả tác giả Leanne Graham / Sincere@april.biz. Ảnh thật trong `minh_chung/`. INTERNET nằm trong manifest chính. APK hiện ký bằng khóa debug theo cấu hình Flutter, dùng cho bài thực hành; chưa cấu hình khóa phát hành riêng cho F8.

| # | Ca theo đề | Kết quả đã xác nhận |
|---|---|---|
| 1 | Mở với mạng tốt | Đạt trên integration và APK release thực tế |
| 2 | Máy bay trước mở app | Release chưa có cache: lỗi mất kết nối và nút Thử lại |
| 3 | Thử lại sau bật mạng | Release tải lại danh sách API thật sau tắt máy bay/bật mạng |
| 4 | Kéo làm mới | Release nhận cử chỉ; mất mạng vẫn giữ bài cũ và báo SnackBar. Widget test thêm ca danh sách rỗng/lỗi 500 |
| 5 | Làm mới mất mạng | Đã thử tắt mạng trước refresh và ngắt sau khi vòng xoay hiện trên release; giữ danh sách cũ, báo mất kết nối; xác nhận ca ngắt bằng chuỗi ảnh |
| 6 | Lọc tại máy | Đạt integration và release khi máy bay: từ khóa không khớp hiện rỗng, đổi `sunt` thấy bài cũ; unit test không thêm HTTP |
| 7 | Chi tiết gọi API tác giả | Đạt integration và release thực tế |
| 8 | Back khi đang tải tác giả | Widget test giữ Future tác giả chờ, Back rồi trả lỗi muộn: không exception/setState sau dispose; không phải thử timing API thật trên thiết bị |
| 9 | UTF-8 / dữ liệu sai kiểu | Đạt unit test với tiếng Việt và trường JSON khác kiểu |
| 10 | Release lặp ca 1–7 | Đã có quan sát release cho 1–7; ca mạng bổ sung chạy cùng Dart với applicationId/namespace `.remaining` để giữ dữ liệu app chính |

Chi tiết giới hạn và ảnh mới: [kiểm thử bổ sung](KIEM_THU_BO_SUNG_2026-12-23.md). Poll UI bỏ lỡ SnackBar của ca ngắt mạng; chuỗi screencap thật xác nhận vòng xoay trước ngắt và dữ liệu/Thông báo lỗi sau ngắt. Không tính script assertion lỗi là tự động đạt. Chưa có video demo hoặc báo cáo Word/PDF.

## Chạy lại

```powershell
flutter pub get
flutter analyze
flutter test
flutter test integration_test/app_test.dart -d emulator-5554
flutter build apk --release
```

APK tại `build/app/outputs/flutter-apk/app-release.apk`. Integration test dùng mạng thật và ghi cache bài viết của chính F8, không dùng CSDL F7.
