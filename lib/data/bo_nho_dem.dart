import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../models/bai_viet.dart';

class BanSao {
  final List<BaiViet> danhSach;
  final DateTime lucLuu;
  const BanSao(this.danhSach, this.lucLuu);
}

class BoNhoDem {
  Future<Database> _mo() async => openDatabase(
    '${await getDatabasesPath()}/f8_cache.db',
    version: 1,
    onCreate: (db, _) => db.execute(
      'CREATE TABLE cache (id INTEGER PRIMARY KEY, json TEXT NOT NULL, saved TEXT NOT NULL)',
    ),
  );
  Future<void> luu(List<BaiViet> ds) async {
    final db = await _mo();
    try {
      await db.insert('cache', {
        'id': 1,
        'json': jsonEncode(
          ds
              .map(
                (b) => {
                  'id': b.id,
                  'userId': b.idTacGia,
                  'title': b.tieuDe,
                  'body': b.noiDung,
                },
              )
              .toList(),
        ),
        'saved': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } finally {
      await db.close();
    }
  }

  Future<BanSao?> doc() async {
    final db = await _mo();
    try {
      final rows = await db.query('cache', where: 'id = ?', whereArgs: [1]);
      if (rows.isEmpty) return null;
      final row = rows.single;
      final list = jsonDecode(row['json'] as String) as List;
      return BanSao(
        list
            .map((j) => BaiViet.fromJson(Map<String, dynamic>.from(j as Map)))
            .toList(),
        DateTime.parse(row['saved'] as String),
      );
    } finally {
      await db.close();
    }
  }
}
