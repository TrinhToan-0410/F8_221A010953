class BaiViet {
  final int id;
  final int idTacGia;
  final String tieuDe;
  final String noiDung;

  const BaiViet({
    required this.id,
    required this.idTacGia,
    required this.tieuDe,
    required this.noiDung,
  });

  factory BaiViet.fromJson(Map<String, dynamic> j) {
    return BaiViet(
      id: _soNguyen(j['id']),
      idTacGia: _soNguyen(j['userId']),
      tieuDe: _chuoi(j['title'])?.trim() ?? '(không có tiêu đề)',
      noiDung: _chuoi(j['body'])?.trim() ?? '',
    );
  }

  /// Nhận int, double, String hay null đều trả ra int.
  static String? _chuoi(Object? v) => v is String ? v : null;

  static int _soNguyen(Object? v) {
    if (v is int) return v;
    if (v is num && v.isFinite) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}

class TacGia {
  final int id;
  final String ten;
  final String email;

  const TacGia({required this.id, required this.ten, required this.email});

  factory TacGia.fromJson(Map<String, dynamic> j) {
    return TacGia(
      id: BaiViet._soNguyen(j['id']),
      ten: BaiViet._chuoi(j['name']) ?? 'Ẩn danh',
      email: BaiViet._chuoi(j['email']) ?? '',
    );
  }
}
