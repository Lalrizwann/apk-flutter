import 'package:chaintodo/pages/tambah_tugas_page.dart';
import 'package:chaintodo/utils/format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('singkatAlamat', () {
    test('memendekkan alamat 42 karakter', () {
      const a = '0x1234567890abcdef1234567890abcdef12345678';
      expect(singkatAlamat(a), '0x123456...345678');
    });

    test('tidak crash pada string pendek', () {
      expect(singkatAlamat('0x12'), '0x12');
    });
  });

  group('pesanRamah', () {
    test('saldo gas tidak cukup', () {
      expect(
        pesanRamah(Exception('insufficient funds for gas')),
        contains('Saldo ETH'),
      );
    });

    test('StateError memakai pesannya sendiri', () {
      expect(
          pesanRamah(StateError('RPC_URL belum diisi')), 'RPC_URL belum diisi');
    });
  });

  group('TambahTugasPage', () {
    testWidgets('menolak judul kosong', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TambahTugasPage()));
      await tester.tap(find.text('Kirim Transaksi'));
      await tester.pump();
      expect(find.text('Judul tidak boleh kosong'), findsOneWidget);
    });

    testWidgets('mengembalikan judul yang sudah di-trim', (tester) async {
      String? hasil;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                hasil = await Navigator.of(context).push<String>(
                  MaterialPageRoute(builder: (_) => const TambahTugasPage()),
                );
              },
              child: const Text('buka'),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '  Belajar  ');
      await tester.tap(find.text('Kirim Transaksi'));
      await tester.pumpAndSettle();

      expect(hasil, 'Belajar');
    });
  });
}
