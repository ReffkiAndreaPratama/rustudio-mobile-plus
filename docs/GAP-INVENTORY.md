# Gap Inventory — Rustudio Mobile+

Status Phase 0: inventaris awal dari source checkout, **bukan hasil uji perangkat**.
Setiap status "Available" berarti ada implementasi di source; belum berarti sudah bekerja sempurna di HP.

Base commit: `0ec5072ee7d0b9f737fa32687f634f93d4974015` (upstream `rustudio-org/rustudio` main).

## Legenda

| Status | Arti |
|---|---|
| Available | Ada implementasi di source checkout |
| Partial | Ada sebagian / masih perlu diverifikasi |
| Unknown | Belum diuji di perangkat atau belum diverifikasi |
| Missing | Tidak ditemukan di checkout |

## Android platform

| Area | Status | Bukti |
|---|---|---|
| Android entry point / NativeActivity | Available | `crates/rustudio-android/src/lib.rs` (`android_main`, `run_android`) |
| Android build script | Available | `tools/android/build-apk.sh`; varian `--arm64`, `--arm32`, `--x86_64`, `--universal` |
| Windows host build | Available (fork) | `tools/android/build-windows.sh`, perubahan fork di `build-apk.sh` |
| AndroidManifest | Available | `tools/android/AndroidManifest.xml`; minSdk 28, targetSdk 35 |
| Activity Java / JNI | Available | `tools/android/java/io/github/rippelz/rustudio/RustudioActivity.java` |
| SAF file open/save | Available (kode) | `RustudioActivity.java`: `ACTION_OPEN_DOCUMENT`, `ACTION_CREATE_DOCUMENT`, `ACTION_OPEN_DOCUMENT_TREE` |
| Keep-alive foreground service | Available | `KeepAliveService.java` |
| Mobile UI | Available | `src/mobile_ui.rs` (`MobileUiState`) |
| Virtual mouse / cursor | Available | `src/virtual_mouse.rs` |
| Virtual keyboard | Available | `src/virtual_keyboard.rs` |
| Touch gestures | Available | `src/viewport.rs` (cfg android/ios), `src/touch_scroll.rs`, `src/ui_pointer.rs` |
| Hardware keyboard/mouse | Available | `vendor/winit` dipatch upstream (lihat komentar di `Cargo.toml`) |
| In-app update | Available | `src/update.rs` (cfg android) |
| Runtime di perangkat fisik | Unknown | Belum ada perangkat terhubung saat build |
| Performa / thermal / memori di HP | Unknown | Belum diukur |

## 12 subsistem target

| # | Subsistem | Status | Bukti utama |
|---|---|---|---|
| 01 | Project Management | Available (kode) | `src/project*.rs`, `src/autosave.rs`, `crates/rustudio-core/src/doc.rs` (`.rbxl/.rbxlx/.rbxm/.rbxmx`) |
| 02 | 3D Editor | Available (kode) | `src/viewport.rs`, `src/part_drag.rs`, `src/command_bar.rs` |
| 03 | Explorer | Available (kode) | `src/explorer.rs` |
| 04 | Properties | Available (kode) | `src/properties.rs`, `src/props_layout.rs` |
| 05 | Luau Script Editor | Available (kode) | `src/script_editor.rs`, `crates/rustudio-engine/src/runtime.rs` |
| 06 | Terrain Editor | Available (kode) | `src/terrain_editor.rs`, `terrain_brush.rs`, `terrain_gen.rs`, `terrain_ui.rs` |
| 07 | UI Editor | Available (kode) | `src/gui_gizmo.rs`, `crates/rustudio-engine/src/gui*.rs` |
| 08 | Play Testing | Available (kode) | `crates/rustudio-player/`, `src/device_sim/` |
| 09 | Asset Manager / Toolbox | Available (kode) | `src/asset_manager/`, `src/toolbox/` |
| 10 | Plugin System | Available (kode) | `src/plugin_host/`, `src/plugin_store/`, `plugins/` |
| 11 | Roblox Cloud | Available (kode) | `src/save_to_roblox.rs`, `src/account_ui.rs`, `crates/rustudio-account` |
| 12 | Advanced Development | Available (kode) | `src/anim_editor/`, `src/device_sim/`, `src/mcp/`, `src/assistant/`, `src/file_sync/` |

## Fork-specific

| Item | Status |
|---|---|
| Launcher icon original Mobile+ | Available (`assets/icons/mobile-plus-*.png`, `tools/android/make_logo.py`) |
| App label "Rustudio Mobile+" | Available (`AndroidManifest.xml`) |
| APK arm64 signed v3 + zipalign | Available (artifact lokal & GitHub Release) |
| APK terpasang dan berjalan di HP | Unknown |
| Test suite lengkap | Unknown (belum dijalankan penuh di fork ini) |
| Release profile build | Unknown (yang ada: profil `agent`) |
| Parity penuh Roblox Studio | Missing (tidak diklaim; lihat `docs/ENGINE-GAPS.md`) |

## Catatan

- `docs/ENGINE-GAPS.md` upstream adalah daftar kekurangan engine API, bukan daftar Android.
- Status "Available" harus dinaikkan/turunkan setelah uji perangkat: touch, keyboard, mouse, Vulkan/GLES, SAF, lifecycle, rotasi, Play/Stop, save/reopen.
- Jangan mengubah status menjadi "done" tanpa bukti uji yang tercatat.
