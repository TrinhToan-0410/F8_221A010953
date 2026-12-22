import 'package:flutter/foundation.dart';

import '../data/dich_vu_api.dart';
import '../models/bai_viet.dart';
import '../data/bo_nho_dem.dart';

enum TrangThai { banDau, dangTai, xong, loi }

class KhoBaiViet extends ChangeNotifier {
  final DichVuApi _api;
  final BoNhoDem? _cache;
  bool _dangTai = false;
  bool _disposed = false;
  DateTime? lucLuu;

  KhoBaiViet({DichVuApi? api, BoNhoDem? cache})
    : _api = api ?? DichVuApi(),
      _cache = cache;

  TrangThai _trangThai = TrangThai.banDau;
  List<BaiViet> _tatCa = const [];
  String _loi = '';
  String _tuKhoa = '';

  TrangThai get trangThai => _trangThai;
  String get loi => _loi;
  String get tuKhoa => _tuKhoa;

  /// Danh sách ĐÃ LỌC để màn hình vẽ. Việc lọc nằm ở đây, không nằm trong
  /// build() của widget — build() có thể bị gọi hàng chục lần mỗi giây.
  List<BaiViet> get danhSach {
    if (_tuKhoa.trim().isEmpty) return List.unmodifiable(_tatCa);
    final k = _tuKhoa.trim().toLowerCase();
    return _tatCa
        .where(
          (b) =>
              b.tieuDe.toLowerCase().contains(k) ||
              b.noiDung.toLowerCase().contains(k),
        )
        .toList();
  }

  int get tongSo => _tatCa.length;

  Future<void> tai({bool lamMoi = false}) async {
    // Đang tải rồi thì đừng gọi chồng lên nhau.
    if (_dangTai || _disposed) return;
    final daTaiThanhCong = _trangThai == TrangThai.xong;
    _dangTai = true;
    _loi = '';

    // Khi kéo để làm mới, giữ nguyên danh sách cũ trên màn hình
    // thay vì xóa trắng rồi hiện vòng xoay — người dùng đỡ chói mắt.
    if (!lamMoi) {
      _trangThai = TrangThai.dangTai;
      notifyListeners();
    }

    try {
      final kq = await _api.layDanhSach();
      if (_disposed) return;
      _tatCa = kq;
      lucLuu = null;
      try {
        await _cache?.luu(kq);
      } catch (_) {
        /* Cache không chặn dữ liệu mạng. */
      }
      if (_disposed) return;
      _loi = '';
      _trangThai = TrangThai.xong;
    } on LoiMang catch (e) {
      if (_disposed) return;
      _loi = e.thongDiep;
      var coBanSao = false;
      if (_tatCa.isEmpty && _cache != null) {
        try {
          final banSao = await _cache.doc();
          if (_disposed) return;
          if (banSao != null) {
            _tatCa = banSao.danhSach;
            lucLuu = banSao.lucLuu;
            coBanSao = true;
          }
        } catch (_) {
          /* Cache lỗi: vẫn báo lỗi mạng ban đầu. */
        }
      }
      if (_disposed) return;
      // Có dữ liệu cũ thì vẫn hiện, chỉ báo lỗi bằng SnackBar.
      _trangThai = _tatCa.isEmpty && !coBanSao && !daTaiThanhCong
          ? TrangThai.loi
          : TrangThai.xong;
    } catch (e) {
      if (_disposed) return;
      _loi = 'Không đọc được dữ liệu. Thử lại sau.';
      _trangThai = _tatCa.isEmpty && !daTaiThanhCong
          ? TrangThai.loi
          : TrangThai.xong;
    }
    _dangTai = false;
    if (!_disposed) notifyListeners();
  }

  void datTuKhoa(String v) {
    if (v == _tuKhoa) return;
    _tuKhoa = v;
    notifyListeners();
  }

  void xoaLoi() {
    if (_loi.isEmpty) return;
    _loi = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _api.dong();
    super.dispose();
  }
}
