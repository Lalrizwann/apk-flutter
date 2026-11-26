# ChainTodo – Aplikasi Flutter Terhubung Blockchain

Mata kuliah Pemrograman Mobile 2 – D4 Teknologi Rekayasa Komputer, Jurusan TIK, Politeknik Negeri Samarinda.

ChainTodo adalah aplikasi to-do list Flutter yang datanya disimpan di smart contract pada testnet **Sepolia**, bukan di server atau database lokal. Setiap tugas menyimpan judul, status selesai, waktu dibuat (`block.timestamp`), dan alamat wallet pembuat.

## Anggota & Pembagian Tugas

| Nama | Tugas |
|---|---|
| ISI NAMA 1 | Smart contract + deploy + verifikasi Etherscan |
| ISI NAMA 2 | UI Flutter |
| ISI NAMA 3 | Integrasi web3dart, dokumentasi |

## Info Kontrak

- Jaringan: Sepolia (chain ID 11155111)
- Alamat kontrak: `0xISI_ALAMAT_KONTRAK`
- Etherscan: https://sepolia.etherscan.io/address/0xISI_ALAMAT_KONTRAK#code
- Kode kontrak: [`contracts/ChainTodo.sol`](contracts/ChainTodo.sol)

## Versi Paket

| Paket | Versi |
|---|---|
| Flutter | ISI hasil `flutter --version` |
| Dart | ISI hasil `flutter --version` |
| web3dart | 2.7.3 (ISI bila sudah diupgrade) |
| http | 1.6.0 |
| flutter_dotenv | 5.2.1 |
| intl | 0.19.0 |

## Cara Menjalankan

1. Pasang Flutter SDK stabil, lalu ambil dependency:
   ```bash
   flutter pub get
   ```
2. Salin `.env.example` menjadi `.env`, lalu isi:
   - `RPC_URL` – endpoint Sepolia (Alchemy/Infura, akun gratis)
   - `CHAIN_ID` – biarkan `11155111`
   - `CONTRACT_ADDRESS` – alamat kontrak di tabel di atas
   - `PRIVATE_KEY` – private key akun MetaMask **khusus tugas** (tanpa `0x`)
3. Pastikan akun itu punya Sepolia ETH dari faucet.
4. Jalankan:
   ```bash
   flutter run                  # emulator / HP Android
   flutter build apk --release  # hasil: build/app/outputs/flutter-apk/app-release.apk
   ```
5. Uji otomatis:
   ```bash
   flutter analyze
   flutter test
   ```

> `.env` terdaftar sebagai asset di `pubspec.yaml`, jadi file itu **harus ada** sebelum `flutter run` atau `flutter build`.

## Fitur

Fitur wajib:
- Daftar tugas dibaca dari kontrak (`jumlahTugas`, `ambilTugas`); tugas selesai dicoret dan dicentang.
- Formulir tambah tugas yang mengirim transaksi `tambahTugas`.
- Tombol "Selesai" yang mengirim transaksi `tandaiSelesai` (hanya untuk pembuat tugas).
- Indikator status transaksi: memproses, berhasil (hash transaksi), gagal (pesan error).
- Refresh lewat tombol dan tarik-untuk-memuat-ulang.
- Konfigurasi terpusat di `.env` dan `lib/config/app_config.dart`.

Fitur bonus:
- Filter tugas: semua, belum selesai, selesai, milik saya.

## Struktur Proyek

```
contracts/ChainTodo.sol          smart contract
assets/abi/ChainTodo.json        ABI kontrak
lib/config/app_config.dart       konfigurasi dari .env (hanya Sepolia)
lib/models/tugas.dart            model data
lib/services/chain_todo_service.dart   komunikasi web3dart <-> kontrak
lib/pages/                       halaman daftar & tambah tugas
lib/utils/                       format alamat, pesan error, filter
test/                            unit & widget test
```

## Keamanan

- `.env` ada di `.gitignore`; tidak ada private key atau seed phrase di repositori.
- Hanya testnet Sepolia; aplikasi menolak `CHAIN_ID` selain 11155111.
- Memakai akun MetaMask khusus tugas, tanpa aset nyata.
- Tidak ada data pribadi yang disimpan on-chain; form memberi peringatan bahwa data on-chain publik dan permanen.

Keterbatasan yang diketahui:
- `.env` ikut dibundel ke dalam APK sebagai asset, sehingga private key di dalamnya bisa diekstrak dari APK. Karena itu hanya akun testnet khusus tugas yang boleh dipakai. Perbaikan yang benar adalah WalletConnect/Reown agar private key tidak berada di aplikasi.
- Build release masih memakai debug signing key.

## Sumber Kode yang Diadaptasi

ISI dengan data nyata, sebutkan bagian yang spesifik. Contoh format:

- Kerangka kontrak `ChainTodo.sol`: dari dokumen tugas; penambahan kami: `require(id < daftar.length)` pada `ambilTugas`.
- Pola `Web3Client`, `DeployedContract`, dan `sendTransaction`: diadaptasi dari video tutorial 4 (ISI bagian/menit), disesuaikan ke Sepolia.
- Struktur proyek Flutter + kontrak: diadaptasi dari video tutorial 5 (ISI bagian).
- Bantuan AI (Claude): ISI bagian yang dibantu, misalnya pembacaan data paralel, penanganan dialog transaksi, terjemahan pesan error, filter tugas, dan unit test.
