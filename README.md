# ChainTodo - Aplikasi Flutter Terhubung Blockchain

Aplikasi daftar tugas (to-do list) Flutter yang datanya disimpan di smart contract pada jaringan uji **Sepolia**.

Proyek kelompok 6, mata kuliah Pemrograman Mobile 2, D4 Teknologi Rekayasa Komputer, Politeknik Negeri Samarinda.

## Alamat Kontrak dan Link Etherscan

| Item | Keterangan |
|---|---|
| Jaringan | Ethereum Sepolia (chain ID `11155111`) |
| Alamat kontrak | `0xDE4792B909700e36bc1F2c66F7fbe1d6310dAa55` |
| Link Etherscan | https://sepolia.etherscan.io/address/0xDE4792B909700e36bc1F2c66F7fbe1d6310dAa55 |

## Versi Paket

| Komponen | Versi |
|---|---|
| Flutter | 3.47.0 (stable) |
| Dart | 3.13.0 |
| web3dart | ^2.7.3 |
| http | ^1.2.2 |
| flutter_dotenv | ^5.1.0 |
| intl | ^0.19.0 |

Versi paket mengikuti `pubspec.yaml`. Versi persisnya ada di `pubspec.lock`.

## Cara Menjalankan Program

### 1. Prasyarat

- Flutter SDK
- Android SDK (disetujui lisensinya dengan `flutter doctor --android-licenses`)
- HP Android dengan USB debugging aktif, atau emulator Android
- Git (jika memakai `git clone`)

Cek kesiapan:

```bash
flutter doctor -v
```

### 2. Ambil proyek

```bash
git clone https://github.com/ronitandu-dev/project-flutter-kel6.git
cd project-flutter-kel6
```

Atau unduh ZIP dari halaman repositori (**Code** > **Download ZIP**), ekstrak, lalu buka foldernya di terminal.

### 3. Pasang dependensi

```bash
flutter pub get
```

### 4. Buat berkas `.env`

`.env` berisi rahasia dan tidak ada di repositori. Buat dari contoh yang tersedia.

Windows (PowerShell):

```powershell
copy .env.example .env
notepad .env
```

macOS atau Linux:

```bash
cp .env.example .env
```

Isi seperti ini:

```
RPC_URL=https://URL_ENDPOINT_SEPOLIA_KAMU
CHAIN_ID=11155111
CONTRACT_ADDRESS=0xDE4792B909700e36bc1F2c66F7fbe1d6310dAa55
PRIVATE_KEY=private_key_akun_tugas_tanpa_0x
```

- `RPC_URL`: endpoint **Ethereum Sepolia** dari Alchemy, Infura, atau GetBlock (akun gratis).
- `PRIVATE_KEY`: private key akun MetaMask **khusus tugas**, tanpa awalan `0x`. Akun ini harus punya Sepolia ETH dari faucet untuk membayar gas.
- Jangan pernah meng-commit `.env`.

### 5. Jalankan aplikasi

```bash
flutter devices
flutter run
```

Pilih perangkat Android jika ada beberapa. Build pertama bisa memakan waktu beberapa menit.

### 6. (Opsional) Buat APK

```bash
flutter build apk --release --target-platform android-arm64
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Jika `.env` diubah, jalankan ulang aplikasi atau build ulang APK karena `.env` ikut dikemas.
