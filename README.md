# Catatan Duit iOS

MVP iOS native SwiftUI: transaksi offline, statistik pemasukan/pengeluaran, tema gelap/terang, font Righteous, logo lokal.

## Build IPA tanpa Mac

1. Buat repository GitHub kosong.
2. Push folder ini ke repository tersebut.
3. Buka tab **Actions** lalu jalankan **Build unsigned iOS**.
4. Setelah selesai, buka run terbaru dan download artifact **CatatanDuit-unsigned**.
5. Ekstrak `CatatanDuit-unsigned.ipa` dari ZIP artifact.

IPA ini belum ditandatangani. Sign/install pakai Sideloadly, Quill, SayoSign, atau eSign dengan sertifikat `.p12` dan provisioning `.mobileprovision` yang valid.

## Build lokal

Butuh macOS + Xcode + XcodeGen:

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project CatatanDuit.xcodeproj -scheme CatatanDuit -sdk iphoneos -destination 'generic/platform=iOS' build
```

## Data

Semua transaksi disimpan lokal sebagai JSON di Application Support. Tidak ada akun, iklan, analytics, atau koneksi internet.
