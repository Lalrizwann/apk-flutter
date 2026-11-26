import 'package:chaintodo/models/tugas.dart';
import 'package:chaintodo/utils/filter_tugas.dart';
import 'package:flutter_test/flutter_test.dart';

Tugas _t(int id, {required bool selesai, required String pembuat}) => Tugas(
      id: id,
      judul: 'Tugas $id',
      selesai: selesai,
      dibuat: DateTime(2026, 1, 1),
      pembuat: pembuat,
    );

void main() {
  const saya = '0xAbCdEf0000000000000000000000000000000001';
  const lain = '0x0000000000000000000000000000000000000002';

  final data = [
    _t(0, selesai: false, pembuat: saya),
    _t(1, selesai: true, pembuat: saya),
    _t(2, selesai: false, pembuat: lain),
    _t(3, selesai: true, pembuat: lain),
  ];

  List<int> ids(FilterTugas f, [String alamat = saya]) =>
      saringTugas(data, f, alamat).map((t) => t.id).toList();

  test('semua mengembalikan seluruh tugas', () {
    expect(ids(FilterTugas.semua), [0, 1, 2, 3]);
  });

  test('belum selesai', () {
    expect(ids(FilterTugas.belumSelesai), [0, 2]);
  });

  test('selesai', () {
    expect(ids(FilterTugas.selesai), [1, 3]);
  });

  test('milik saya tidak peduli huruf besar/kecil', () {
    expect(ids(FilterTugas.milikSaya), [0, 1]);
    expect(ids(FilterTugas.milikSaya, saya.toLowerCase()), [0, 1]);
  });

  test('daftar kosong aman', () {
    expect(saringTugas([], FilterTugas.milikSaya, saya), isEmpty);
  });
}
