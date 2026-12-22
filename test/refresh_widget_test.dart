import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:f8_tin_tuc/data/dich_vu_api.dart';
import 'package:f8_tin_tuc/main.dart';
import 'package:f8_tin_tuc/state/kho_bai_viet.dart';

void main() {
  testWidgets('Kéo làm mới lỗi vẫn giữ danh sách rỗng và báo SnackBar', (
    t,
  ) async {
    var calls = 0;
    final kho = KhoBaiViet(
      api: DichVuApi(
        client: MockClient(
          (_) async =>
              ++calls == 1 ? http.Response('[]', 200) : http.Response('', 500),
        ),
      ),
    );
    await t.pumpWidget(MaterialApp(home: ManDanhSach(kho: kho)));
    await t.pumpAndSettle();
    expect(kho.trangThai, TrangThai.xong);
    await t.drag(find.byType(ListView), const Offset(0, 400));
    await t.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('Không có bài viết nào khớp từ khóa.'), findsOneWidget);
    expect(find.textContaining('500'), findsOneWidget);
    expect(kho.trangThai, TrangThai.xong);
    expect(t.takeException(), isNull);
  });
}
