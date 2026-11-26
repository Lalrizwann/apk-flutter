import 'package:flutter_dotenv/flutter_dotenv.dart';

/// SATU berkas konfigurasi: semua nilai dibaca dari .env
/// (alamat kontrak, RPC URL, chain ID, private key).
class AppConfig {
  /// Mengambil variabel wajib; melempar pesan jelas bila belum diisi.
  static String _wajib(String kunci) {
    final v = dotenv.env[kunci]?.trim();
    if (v == null || v.isEmpty) {
      throw StateError('$kunci belum diisi di file .env');
    }
    return v;
  }

  static String get rpcUrl => _wajib('RPC_URL');
  static String get contractAddress => _wajib('CONTRACT_ADDRESS');
  static String get privateKey => _wajib('PRIVATE_KEY');
  static const int chainIdSepolia = 11155111;

  /// Hanya Sepolia yang diizinkan (aturan tugas: dilarang memakai mainnet).
  static int get chainId {
    final id = int.tryParse(dotenv.env['CHAIN_ID'] ?? '') ?? chainIdSepolia;
    if (id != chainIdSepolia) {
      throw StateError(
        'Hanya jaringan Sepolia ($chainIdSepolia) yang diizinkan, bukan $id. '
        'Periksa CHAIN_ID di file .env.',
      );
    }
    return id;
  }

  static const String abiAsset = 'assets/abi/ChainTodo.json';
  static const String explorerTx = 'https://sepolia.etherscan.io/tx/';
}
