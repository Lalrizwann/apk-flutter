import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:intl/intl.dart';

import '../config/app_config.dart';
import '../models/tugas.dart';
import '../services/chain_todo_service.dart';
import '../utils/filter_tugas.dart';
import '../utils/format.dart';
import 'tambah_tugas_page.dart';

class DaftarTugasPage extends StatefulWidget {
  const DaftarTugasPage({super.key});

  @override
  State<DaftarTugasPage> createState() => _DaftarTugasPageState();
}

class _DaftarTugasPageState extends State<DaftarTugasPage> {
  final _service = ChainTodoService();
  List<Tugas> _tugas = [];
  FilterTugas _filter = FilterTugas.semua;
  bool _loading = true;
  bool _sending = false; // mencegah transaksi ganda
  String? _error;

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      await _service.init();
      await _muat();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = pesanRamah(e);
      });
    }
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.ambilSemua();
      if (!mounted) return;
      setState(() {
        _tugas = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = pesanRamah(e);
      });
    }
  }

  /// Indikator status transaksi: memproses -> berhasil (hash) / gagal (error).
  Future<void> _kirim(Future<String> Function() aksi, String pesan) async {
    if (_sending) return;
    _sending = true;

    // Ambil referensi SEBELUM await agar tidak memakai context setelah jeda.
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    unawaited(showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(pesan)),
          ]),
        ),
      ),
    ));

    String? hash;
    Object? galat;
    try {
      hash = await aksi();
      await _service.tunggu(hash);
    } catch (e) {
      galat = e;
    } finally {
      _sending = false;
    }

    navigator.pop(); // tutup dialog loading (aman walau halaman sudah dibuang)
    if (!mounted) return;

    if (galat == null) {
      final h = hash!;
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.green[700],
        duration: const Duration(seconds: 8),
        content: Text('Berhasil ✔\nHash: $h'),
        action: SnackBarAction(
          label: 'Salin link',
          onPressed: () => Clipboard.setData(
            ClipboardData(text: '${AppConfig.explorerTx}$h'),
          ),
        ),
      ));
      await _muat();
    } else {
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.red[700],
        duration: const Duration(seconds: 8),
        content: Text('Gagal ✘\n${pesanRamah(galat)}'),
      ));
    }
  }

  Future<void> _tambah() async {
    final judul = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const TambahTugasPage()),
    );
    if (judul == null || !mounted) return;
    await _kirim(() => _service.tambahTugas(judul), 'Mengirim tugas baru...');
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy HH:mm');
    final siap = _service.siap;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ChainTodo'),
            if (siap)
              Text(
                singkatAlamat(_service.alamatSaya),
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: (_loading || !siap) ? null : _muat,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_loading || !siap) ? null : _tambah,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          _barisFilter(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: siap ? _muat : _mulai,
              child: _isi(fmt),
            ),
          ),
        ],
      ),
    );
  }

  /// Filter tugas (fitur bonus): semua / belum selesai / selesai / milik saya.
  Widget _barisFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final f in FilterTugas.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(f.label),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
            ),
        ],
      ),
    );
  }

  Widget _isi(DateFormat fmt) {
    if (_loading && _tugas.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ListView(children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _service.siap ? _muat : _mulai,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ]),
        ),
      ]);
    }
    if (_tugas.isEmpty) {
      return ListView(children: const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Text('Belum ada tugas. Tekan "Tambah".'),
        ),
      ]);
    }

    final tampil = saringTugas(_tugas, _filter, _service.alamatSaya);
    if (tampil.isEmpty) {
      return ListView(children: const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Text('Tidak ada tugas untuk filter ini.'),
        ),
      ]);
    }

    return ListView.separated(
      itemCount: tampil.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final t = tampil[i];
        final milikSaya =
            t.pembuat.toLowerCase() == _service.alamatSaya.toLowerCase();
        return ListTile(
          leading: Icon(
            t.selesai ? Icons.check_circle : Icons.radio_button_unchecked,
            color: t.selesai ? Colors.green : null,
          ),
          title: Text(
            t.judul,
            style: TextStyle(
              decoration: t.selesai ? TextDecoration.lineThrough : null,
              color: t.selesai ? Colors.grey : null,
            ),
          ),
          subtitle: Text(
            '#${t.id} • ${fmt.format(t.dibuat)}\n${singkatAlamat(t.pembuat)}',
          ),
          isThreeLine: true,
          trailing: (!t.selesai && milikSaya)
              ? TextButton(
                  onPressed: () => _kirim(
                    () => _service.tandaiSelesai(t.id),
                    'Menandai selesai...',
                  ),
                  child: const Text('Selesai'),
                )
              : null,
        );
      },
    );
  }
}
