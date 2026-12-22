import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:http/testing.dart';
import 'package:f8_tin_tuc/main.dart';
import 'package:f8_tin_tuc/data/bo_nho_dem.dart';
import 'package:f8_tin_tuc/data/dich_vu_api.dart';
import 'package:f8_tin_tuc/state/kho_bai_viet.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('API thật, tìm kiếm, chi tiết tác giả và SQLite ngoại tuyến', (
    tester,
  ) async {
    await tester.pumpWidget(const UngDungTinTuc());
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 45),
    );
    expect(find.byType(ListTile), findsWidgets);
    final tile = tester.widget<ListTile>(find.byType(ListTile).first);
    final title = (tile.title! as Text).data!;
    await tester.enterText(find.byType(SearchBar), 'khong_co_bai_nao_98765');
    await tester.pumpAndSettle();
    expect(find.text('Không có bài viết nào khớp từ khóa.'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), title);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 45),
    );
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final cache = BoNhoDem();
    final saved = await cache.doc();
    expect(saved, isNotNull);
    expect(saved!.danhSach, isNotEmpty);
    final offline = KhoBaiViet(
      cache: cache,
      api: DichVuApi(
        client: MockClient((_) async => throw const SocketException('offline')),
      ),
    );
    await offline.tai();
    expect(offline.trangThai, TrangThai.xong);
    expect(offline.tongSo, saved.danhSach.length);
    expect(offline.lucLuu, isNotNull);
    offline.dispose();
  });
}
