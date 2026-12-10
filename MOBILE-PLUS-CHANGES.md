# Rustudio Mobile+ — perubahan fork

Status: **baseline Android berhasil dibangun**. APK sudah dihasilkan dan diverifikasi secara lokal. Belum diuji pada perangkat Android fisik.

## Sumber dan identitas

- Basis: `rustudio-org/rustudio`
- Commit basis: `0ec5072ee7d0b9f737fa32687f634f93d4974015`
- Branch kerja: `rustudio-mobile-plus`
- Lisensi: GPL-3.0-only (mengikuti upstream)
- Rustudio Mobile+ adalah nama kerja fork, bukan produk resmi atau didukung Roblox Corporation.

## Perubahan yang sudah dibuat

### `tools/android/build-windows.sh` (baru)

Wrapper untuk menjalankan `build-apk.sh` dari Git for Windows: mengubah `JAVA_HOME` dan `ANDROID_HOME` dari path Windows ke path Unix, lalu menambahkan `$JAVA_HOME/bin` dan `$HOME/.cargo/bin` ke `PATH`.

### `tools/android/make_logo.py` + `assets/icons/mobile-plus-*.png` (baru)

Logo aplikasi original, dibuat prosedural dengan Pillow: rounded-square dark teal, isometric block, play triangle, dan tanda plus. Tidak memakai logo Roblox, teks, atau karakter berhak cipta. Generator disimpan agar aset bisa dibuat ulang.

### `tools/android/AndroidManifest.xml`

Label aplikasi dan activity diubah menjadi **Rustudio Mobile+**. Package name tetap `io.github.rippelz.rustudio` agar struktur upstream dan JNI tidak berubah.

### `tools/android/build-apk.sh`

Menambahkan dukungan host Windows untuk build APK Android:

- mendeteksi `MINGW*`, `MSYS*`, `CYGWIN*` dan memilih `HOST_TAG=windows-x86_64`;
- menggunakan launcher NDK `clang`/`clang++` berekstensi `.cmd` pada Windows;
- menggunakan `aapt2.exe`, `d8.bat`, `zipalign.exe`, dan `apksigner.bat` pada Windows;
- menjaga perilaku Linux/macOS tetap sama;
- fallback packaging: jika `zip` tidak ada, mencoba `python3` lalu `python` yang benar-benar dapat dijalankan, bukan hanya `python3` dari Windows App Execution Alias;
- launcher icons kini diambil dari `assets/icons/mobile-plus-*.png`.

Alasan: skrip upstream hanya menangani `linux-x86_64` dan `darwin-x86_64`. Mesin pengembangan saat ini adalah Windows, sehingga dukungan host Windows diperlukan untuk menghasilkan APK dari checkout ini.

Perubahan ini belum dihulu (upstream) dan merupakan modifikasi fork.

## Lingkungan build yang dipakai

- Rust: rustup 1.29.3, toolchain 1.100.1
- Target Rust: `aarch64-linux-android`
- JDK: Microsoft OpenJDK 17 (`C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot`)
- Android SDK: `C:\Users\tama\AppData\Local\Temp\opencode\android-sdk`
- Android SDK Platform 35, Build Tools 35.0.0, NDK 27.0.12077973
- Shell: Git for Windows (`E:\Git\bin\bash.exe`)
- ABI target: `arm64-v8a`

## Cara membangun ulang

Dari PowerShell:

```powershell
$env:JAVA_HOME = 'C:/Program Files/Microsoft/jdk-17.0.21.103-hotspot'
$env:ANDROID_HOME = 'C:/Users/tama/AppData/Local/Temp/opencode/android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
& 'E:\Git\bin\bash.exe' 'tools/android/build-windows.sh' --arm64 --profile agent
```

Output: `target/android/rustudio-<version>-arm64-v8a.apk`.

## Hasil build

Perintah yang berhasil:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Microsoft\jdk-17.0.21.103-hotspot'
$env:ANDROID_HOME = 'C:\Users\tama\AppData\Local\Temp\opencode\android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
& 'E:\Git\bin\bash.exe' 'tools/android/build-windows.sh' --arm64 --profile agent
```

Artifact:

- `target/android/rustudio-0.10.4-arm64-v8a.apk`
- Ukuran: 41.778.231 byte
- SHA-256: `5E3D064D25089CDFC2565EA07A393B2EB36168C6C41E7C1DB525D2041175CE47`
- Version: `0.10.4`
- versionCode: `1004015`
- ABI: `arm64-v8a`
- Profile: `agent` (optimized, faster incremental build; bukan profil `release` upstream)

Verifikasi lokal:

- `apksigner verify --verbose`: **Verifies**, v3 signature scheme, 1 signer.
- `zipalign -c -p 4`: passed.
- Isi APK: `classes.dex`, `AndroidManifest.xml`, `lib/arm64-v8a/librustudio_android.so`, `lib/arm64-v8a/libc++_shared.so`, `assets/resources/api-dump.json`, plugins, signature META-INF.

Yang **belum** diverifikasi:

- instal dan running di perangkat Android fisik;
- touch/gesture, renderer Vulkan/GLES, SAF file picker, lifecycle, dan pain terbaik nyata;
- test suite lengkap `cargo test --workspace`;
- build profil `release`;
- compatibilitas penuh Roblox Studio;
- fitur Mobile+ tambahan di luar baseline Rustudio upstream.

## Catatan lisensi

Fork ini harus tetap GPL-3.0-only, mempertahankan copyright/license notices upstream, menyertakan CREDITS.md dan lisensi vendor, serta menyatakan modifikasi ini saat mendistribusikan APK/source.
