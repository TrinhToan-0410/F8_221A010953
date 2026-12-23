import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:f8_tin_tuc/main.dart';
import 'package:f8_tin_tuc/data/dich_vu_api.dart';
import 'package:f8_tin_tuc/models/bai_viet.dart';

void main() {
  testWidgets('Back khi tác giả đang tải không cập nhật widget đã dispose', (
    t,
  ) async {
    final pending = Completer<http.Response>();
    final api = DichVuApi(client: MockClient((_) => pending.future));
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ManChiTiet(
                    api: api,
                    baiViet: const BaiViet(
                      id: 1,
                      idTacGia: 1,
                      tieuDe: 'Bài thử',
                      noiDung: 'Nội dung',
                    ),
                  ),
                ),
              ),
              child: const Text('Mở bài'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Mở bài'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Đang lấy thông tin tác giả…'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    pending.complete(http.Response('', 500));
    await t.pump();
    expect(find.text('Mở bài'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
