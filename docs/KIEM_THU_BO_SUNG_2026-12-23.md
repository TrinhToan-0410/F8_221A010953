# Kiểm thử bổ sung F8 — 23/12/2026

APK **release** của bản thử có applicationId và namespace `vn.edu.vhu.ltdd.f8_tin_tuc.remaining`. Dùng cùng mã Dart với dự án chính, không dùng MockClient trong các ca mạng trên máy ảo dưới đây.

| Ca | Kết quả |
|---|---|
| Bật máy bay, tắt Wi-Fi/data trước mở app chưa có cache | Hiện lỗi mất kết nối và nút Thử lại |
| Bật lại mạng rồi Thử lại | Tải được danh sách từ API thật |
| Tắt mạng khi đã có danh sách rồi kéo refresh | Danh sách cũ còn, SnackBar báo mất kết nối |
| Ngắt mạng sau khi refresh đã bắt đầu | Ảnh trước ngắt có vòng xoay; sau bật máy bay, danh sách cũ còn và SnackBar báo mất kết nối |
| Lọc khi máy bay đang bật | Từ khóa không khớp hiện rỗng; đổi sang `sunt` lại hiện bài đã có, không cần mạng |
| Back khi tác giả còn tải | Widget test dùng Future mạng đang chờ: đóng chi tiết rồi trả lỗi muộn không gây exception/setState sau dispose |

Tổng bộ test hiện tại **18/18 đạt**, analyzer không lỗi: [log](bo_sung_test_2026-12-23.txt). Hai widget test kiểm tra refresh rỗng/lỗi và Back khi Future tác giả chưa hoàn tất; 16 ca còn lại kiểm tra model/API/state. Ca Back có trì hoãn được kiểm soát bằng MockClient; không gọi đây là thử timing trên API thật.

[Đối chiếu mạng](doi_chieu_ngoai_tuyen.json). Đã trả máy bay/Wi-Fi/data về trạng thái trước thử trong `finally`.

- [Mở khi mất mạng](minh_chung/bo_sung_01_mat_mang.png), [Thử lại sau bật mạng](minh_chung/bo_sung_02_thu_lai.png).
- [Refresh mất mạng](minh_chung/bo_sung_03_refresh_mat_mang.png), [lọc rỗng ngoại tuyến](minh_chung/bo_sung_04_loc_rong_ngoai_tuyen.png), [lọc ra bài khi vẫn ngoại tuyến](minh_chung/bo_sung_05_loc_ngoai_tuyen.png).
- [Refresh đang chạy trước khi ngắt](minh_chung/bo_sung_06_request_dang_cho.png), [sau ngắt mạng, dữ liệu cũ và SnackBar](minh_chung/bo_sung_07_ngat_khi_refresh.png).

Ca ngắt khi refresh dùng mạng di động emulator, Wi-Fi tắt, giới hạn tốc độ 1:1 kbit/s rồi bật máy bay sau ảnh vòng xoay. Đã trả tốc độ về 0:0 (không giới hạn), độ trễ 0:0 và máy bay/Wi-Fi/data về ban đầu. Poll UI hierarchy bỏ lỡ SnackBar ngắn nên script assertion không đạt; chuỗi screencap nhanh sau đó được đọc trực tiếp để xác nhận kết quả. Đây là quan sát trên APK thật, không phải một test tự động đạt. Không khẳng định đã ngắt ở byte cụ thể trong response HTTP. Chưa kiểm tra mọi lỗi đĩa hoặc mọi kiểu bàn phím/font trên nhiều thiết bị.

Thay đổi mã ứng dụng chỉ thêm tham số API tùy chọn cho màn chi tiết để kiểm soát Future trong test Back; khi chạy thông thường vẫn tạo `DichVuApi` như trước. Không phát hiện lỗi ứng dụng trong các ca bổ sung.
