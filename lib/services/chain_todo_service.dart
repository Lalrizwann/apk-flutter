import 'dart:async';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';

import '../config/app_config.dart';
import '../models/tugas.dart';

class ChainTodoService {
  Web3Client? _clientOrNull;
  late DeployedContract _contract;
  late EthPrivateKey _credentials;

  late ContractFunction _fnJumlah;
  late ContractFunction _fnAmbil;
  late ContractFunction _fnTambah;
  late ContractFunction _fnSelesai;

  late int _chainId;
  bool _siap = false;

  /// True bila init() sudah berhasil (alamatSaya aman dipakai).
  bool get siap => _siap;

  Web3Client get _client => _clientOrNull!;

  String get alamatSaya => _credentials.address.hexEip55;

  /// Aman dipanggil berulang (mis. tombol "Coba lagi").
  Future<void> init() async {
    if (_siap) return;

    // Siapkan semua dulu; client dibuat terakhir agar tidak bocor bila gagal.
    // AppConfig.chainId menolak selain Sepolia, jadi gagal sejak awal.
    final chain = AppConfig.chainId;
    final cred = EthPrivateKey.fromHex(AppConfig.privateKey);
    final abiJson = await rootBundle.loadString(AppConfig.abiAsset);
    final kontrak = DeployedContract(
      ContractAbi.fromJson(abiJson, 'ChainTodo'),
      EthereumAddress.fromHex(AppConfig.contractAddress),
    );

    _chainId = chain;
    _credentials = cred;
    _contract = kontrak;
    _fnJumlah = kontrak.function('jumlahTugas');
    _fnAmbil = kontrak.function('ambilTugas');
    _fnTambah = kontrak.function('tambahTugas');
    _fnSelesai = kontrak.function('tandaiSelesai');
    _clientOrNull = Web3Client(AppConfig.rpcUrl, http.Client());
    _siap = true;
  }

  // ---------- BACA (view, gratis) ----------
  Future<Tugas> _ambilSatu(int i) async {
    final r = await _client.call(
      contract: _contract,
      function: _fnAmbil,
      params: [BigInt.from(i)],
    );
    return Tugas(
      id: i,
      judul: r[0] as String,
      selesai: r[1] as bool,
      dibuat:
          DateTime.fromMillisecondsSinceEpoch((r[2] as BigInt).toInt() * 1000),
      pembuat: (r[3] as EthereumAddress).hexEip55,
    );
  }

  Future<List<Tugas>> ambilSemua() async {
    final hasil = await _client
        .call(contract: _contract, function: _fnJumlah, params: []);
    final jumlah = (hasil.first as BigInt).toInt();

    // Paralel per 10 permintaan: jauh lebih cepat daripada satu per satu,
    // tetapi tidak membanjiri RPC sehingga aman dari rate limit.
    const ukuranBatch = 10;
    final daftar = <Tugas>[];
    for (var awal = 0; awal < jumlah; awal += ukuranBatch) {
      final akhir = awal + ukuranBatch < jumlah ? awal + ukuranBatch : jumlah;
      daftar.addAll(await Future.wait([
        for (var i = awal; i < akhir; i++) _ambilSatu(i),
      ]));
    }
    return daftar.reversed.toList(); // terbaru di atas
  }

  // ---------- TULIS (transaksi, butuh gas) ----------
  Future<String> tambahTugas(String judul) {
    return _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: _fnTambah,
        parameters: [judul],
      ),
      chainId: _chainId,
    );
  }

  Future<String> tandaiSelesai(int id) {
    return _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: _fnSelesai,
        parameters: [BigInt.from(id)],
      ),
      chainId: _chainId,
    );
  }

  /// Menunggu transaksi masuk blok.
  /// Melempar StateError bila di-revert, TimeoutException bila terlalu lama.
  Future<void> tunggu(String hash) async {
    for (var i = 0; i < 60; i++) {
      final receipt = await _client.getTransactionReceipt(hash);
      if (receipt != null) {
        if (receipt.status == false) {
          throw StateError('Transaksi ditolak oleh kontrak (revert).');
        }
        return;
      }
      await Future.delayed(const Duration(seconds: 3));
    }
    throw TimeoutException('Timeout menunggu konfirmasi transaksi');
  }

  void dispose() => _clientOrNull?.dispose();
}
