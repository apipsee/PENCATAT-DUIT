# CADUT

**Catatan Duit** — pencatat pengeluaran offline untuk Android dan iPhone. Tanpa akun, iklan, analytics, atau koneksi internet.

## Fitur

- Catat pemasukan dan pengeluaran.
- Filter transaksi per bulan dan jenis.
- Statistik pemasukan/pengeluaran.
- Tema terang dan gelap.
- Tampilan responsif mengikuti ukuran layar.
- Data tersimpan lokal di perangkat.

## Download

| Platform | Versi terbaru | File |
|---|---|---|
| Android | v1.3.4 | [APK](https://github.com/apipsee/PENCATAT-DUIT/releases/download/v1.3.4-android/Catatan-Duit-v1.3.4.apk) |
| iPhone | v1.0.4 | [IPA unsigned](https://github.com/apipsee/PENCATAT-DUIT/releases/download/v1.0.4/CADUT-v1.0.4-unsigned.ipa) |

Semua versi: [GitHub Releases](https://github.com/apipsee/PENCATAT-DUIT/releases)

### Install Android

Download APK, lalu izinkan instalasi dari sumber tidak dikenal bila diminta.

### Install iPhone

IPA belum ditandatangani. Sign dan install menggunakan:

- **Sideloadly** + Apple ID, atau
- **eSign** dengan sertifikat `.p12` dan provisioning `.mobileprovision` yang valid.

## Source iOS

Repository ini berisi source iOS native SwiftUI.

```text
CatatanDuit/           App, model, storage, theme, views
CatatanDuitUITests/    UI test simulator
scripts/               Script pengujian simulator
.github/workflows/     Build IPA unsigned via GitHub Actions
```

### Build lewat GitHub Actions

1. Buka tab **Actions**.
2. Pilih **Build CADUT iOS (unsigned)**.
3. Jalankan workflow.
4. Download artifact **CatatanDuit-unsigned**.
5. Ekstrak `CatatanDuit-unsigned.ipa` dari ZIP.

### Build lokal

Butuh macOS, Xcode, dan XcodeGen:

```bash
brew install xcodegen
xcodegen generate
xcodebuild \
  -project CatatanDuit.xcodeproj \
  -scheme CatatanDuit \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Privasi

Semua data transaksi disimpan lokal sebagai JSON di Application Support. Tidak dikirim ke server.
