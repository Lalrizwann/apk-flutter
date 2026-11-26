/// Memendekkan alamat: 0x1234567890abcdef... -> 0x123456...abcdef.
/// Aman untuk string pendek (tidak melempar RangeError).
String singkatAlamat(String a) {
  if (a.length <= 14) return a;
  return '${a.substring(0, 8)}...${a.substring(a.length - 6)}';
}

/// Mengubah error teknis menjadi pesan yang bisa dipahami pengguna.
String pesanRamah(Object e) {
  if (e is StateError) return e.message;
  final s = e.toString().toLowerCase();
  if (s.contains('insufficient funds')) {
    return 'Saldo ETH Sepolia tidak cukup untuk membayar gas.';
  }
  if (s.contains('revert')) return 'Transaksi ditolak oleh kontrak.';
  if (s.contains('timeout')) {
    return 'Transaksi belum terkonfirmasi. Cek hash di Etherscan.';
  }
  if (s.contains('nonce')) {
    return 'Nonce bermasalah. Tunggu transaksi sebelumnya selesai.';
  }
  if (s.contains('socketexception') || s.contains('failed host lookup')) {
    return 'Tidak ada koneksi, atau RPC tidak bisa dijangkau.';
  }
  return 'Terjadi kesalahan: $e';
}
