import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:f8_tin_tuc/data/dich_vu_api.dart';
import 'package:f8_tin_tuc/models/bai_viet.dart';
import 'package:f8_tin_tuc/state/kho_bai_viet.dart';
import 'package:f8_tin_tuc/data/bo_nho_dem.dart';

class EmptyCache extends BoNhoDem {
  @override
  Future<BanSao?> doc() async => BanSao(const [], DateTime(2026));
}

void main() {
  const post = '[{"id":1,"userId":2,"title":"Tiếng Việt","body":"Nội dung"}]';
  DichVuApi api(MockClient client) => DichVuApi(client: client);
  test('Failed refresh preserves a successful empty result', () async {
    var calls = 0;
    final kho = KhoBaiViet(
      api: api(
        MockClient(
          (_) async =>
              ++calls == 1 ? http.Response('[]', 200) : http.Response('', 500),
        ),
      ),
    );
    await kho.tai();
    await kho.tai(lamMoi: true);
    expect(kho.trangThai, TrangThai.xong);
    expect(kho.danhSach, isEmpty);
    expect(kho.loi, contains('500'));
    kho.dispose();
  });
  test('Invalid UTF8 becomes a readable domain error', () async {
    final service = api(
      MockClient((_) async => http.Response.bytes([0xff], 200)),
    );
    await expectLater(service.layDanhSach(), throwsA(isA<LoiMang>()));
    service.dong();
  });
  test('An empty offline snapshot is a successful empty state', () async {
    final kho = KhoBaiViet(
      api: api(MockClient((_) async => throw const SocketException('offline'))),
      cache: EmptyCache(),
    );
    await kho.tai();
    expect(kho.trangThai, TrangThai.xong);
    expect(kho.danhSach, isEmpty);
    expect(kho.lucLuu, DateTime(2026));
    kho.dispose();
  });
  test('UTF8, query parameters and author endpoint', () async {
    final service = api(
      MockClient((request) async {
        if (request.url.path == '/posts') {
          expect(request.url.queryParameters['_limit'], '30');
          return http.Response.bytes(utf8.encode(post), 200);
        }
        expect(request.url.path, '/users/2');
        return http.Response('{"id":2,"name":"Toan","email":"a@b.com"}', 200);
      }),
    );
    expect((await service.layDanhSach()).single.tieuDe, 'Tiếng Việt');
    expect((await service.layTacGia(2)).ten, 'Toan');
    service.dong();
  });
  for (final code in [404, 500, 503, 403]) {
    test('HTTP $code has distinct status message', () async {
      final service = api(MockClient((_) async => http.Response('', code)));
      await expectLater(
        service.layDanhSach(),
        throwsA(
          isA<LoiMang>().having(
            (e) => e.thongDiep,
            'status',
            contains('$code'),
          ),
        ),
      );
      service.dong();
    });
  }
  test('SocketException becomes network message', () async {
    final service = api(
      MockClient((_) async => throw const SocketException('offline')),
    );
    await expectLater(
      service.layDanhSach(),
      throwsA(
        isA<LoiMang>().having(
          (e) => e.thongDiep,
          'message',
          contains('Không có kết nối'),
        ),
      ),
    );
    service.dong();
  });
  test('TimeoutException becomes timeout message', () async {
    final service = DichVuApi(
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return http.Response('[]', 200);
      }),
      hanCho: const Duration(milliseconds: 1),
    );
    await expectLater(
      service.layDanhSach(),
      throwsA(
        isA<LoiMang>().having(
          (e) => e.thongDiep,
          'message',
          contains('quá chậm'),
        ),
      ),
    );
    service.dong();
  });
  for (final body in ['invalid json', '{}']) {
    test('Malformed response $body becomes domain error', () async {
      final service = api(MockClient((_) async => http.Response(body, 200)));
      await expectLater(service.layDanhSach(), throwsA(isA<LoiMang>()));
      service.dong();
    });
  }
  test('Unexpected JSON field types have safe defaults', () {
    final b = BaiViet.fromJson({
      'id': '3',
      'userId': 4.0,
      'title': 5,
      'body': [],
    });
    expect(b.id, 3);
    expect(b.idTacGia, 4);
    expect(b.noiDung, '');
    expect(b.tieuDe, '(không có tiêu đề)');
    expect(TacGia.fromJson({'name': false}).ten, 'Ẩn danh');
  });
  test('Refresh failure retains data; filtering does not call API', () async {
    var calls = 0;
    final kho = KhoBaiViet(
      api: api(
        MockClient((_) async {
          calls++;
          return calls == 1
              ? http.Response.bytes(utf8.encode(post), 200)
              : http.Response('', 500);
        }),
      ),
    );
    await kho.tai();
    expect(kho.trangThai, TrangThai.xong);
    kho.datTuKhoa(' tiếng ');
    expect(kho.danhSach.length, 1);
    kho.datTuKhoa('missing');
    expect(kho.danhSach, isEmpty);
    expect(calls, 1);
    await kho.tai(lamMoi: true);
    expect(kho.tongSo, 1);
    expect(kho.trangThai, TrangThai.xong);
    expect(kho.loi, contains('500'));
    kho.dispose();
  });
  test('Initial failure can retry into empty result', () async {
    var calls = 0;
    final kho = KhoBaiViet(
      api: api(
        MockClient(
          (_) async =>
              http.Response(++calls == 1 ? '' : '[]', calls == 1 ? 404 : 200),
        ),
      ),
    );
    await kho.tai();
    expect(kho.trangThai, TrangThai.loi);
    await kho.tai();
    expect(kho.trangThai, TrangThai.xong);
    expect(kho.danhSach, isEmpty);
    kho.dispose();
  });
  test(
    'Concurrent load prevented and disposed notifier stays silent',
    () async {
      final pending = Completer<http.Response>();
      var calls = 0;
      final kho = KhoBaiViet(
        api: api(
          MockClient((_) {
            calls++;
            return pending.future;
          }),
        ),
      );
      final loading = kho.tai();
      await kho.tai(lamMoi: true);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      kho.dispose();
      pending.complete(http.Response.bytes(utf8.encode(post), 200));
      await expectLater(loading, completes);
    },
  );
}
