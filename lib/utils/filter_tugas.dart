import '../models/tugas.dart';

/// Pilihan filter daftar tugas (fitur bonus).
enum FilterTugas {
  semua('Semua'),
  belumSelesai('Belum selesai'),
  selesai('Selesai'),
  milikSaya('Milik saya');

  const FilterTugas(this.label);
  final String label;
}

/// Menyaring daftar tugas. [alamatSaya] dibandingkan tanpa peduli huruf
/// besar/kecil (alamat EIP-55 mencampur huruf besar dan kecil).
List<Tugas> saringTugas(
  List<Tugas> semua,
  FilterTugas filter,
  String alamatSaya,
) {
  final saya = alamatSaya.toLowerCase();
  return semua.where((t) {
    switch (filter) {
      case FilterTugas.semua:
        return true;
      case FilterTugas.belumSelesai:
        return !t.selesai;
      case FilterTugas.selesai:
        return t.selesai;
      case FilterTugas.milikSaya:
        return t.pembuat.toLowerCase() == saya;
    }
  }).toList();
}
