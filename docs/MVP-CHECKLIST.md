# MVP Device Checklist

Tujuan MVP: satu alur kerja lengkap yang bisa dipakai **di HP dengan jari**, tanpa keyboard.
Jalankan `tools/android/smoke-test.sh` lebih dulu; checklist ini untuk hal yang tidak bisa dicek otomatis.

Catat hasil dengan: PASS / FAIL / PARTIAL + catatan, perangkat, dan OS.

## Perangkat

| Item | Hasil | Catatan |
|---|---|---|
| Model, Android version, ABI | | |
| Install APK berhasil | | |
| Launch tanpa crash | | |
| First-run content download selesai | | butuh internet |
| Vulkan / OpenGL ES backend yang dipakai | | lihat Output/Settings |
| Rotasi portrait ↔ landscape | | |
| Keyboard virtual muncul/hilang benar | | |

## Alur MVP (touch-only)

| # | Skenario | Hasil |
|---|---|---|
| 1 | Buat project baru dari template kosong | |
| 2 | Insert Part, Sphere, Cylinder, Wedge | |
| 3 | Pilih object di Explorer, rename, duplicate, delete | |
| 4 | Edit Position/Size/Orientation di Properties | |
| 5 | Move/Scale/Rotate gizmo dengan jari + snap | |
| 6 | Undo/redo semua operasi di atas | |
| 7 | Orbit/pan/zoom kamera (dua jari, pinch) | |
| 8 | Insert Model dari Toolbox/local asset | |
| 9 | Buat Script dan LocalScript, ketik Luau, jalankan | |
| 10 | Output menampilkan hasil / error script | |
| 11 | Insert ScreenGui + Frame + TextLabel | |
| 12 | Play → bergerak/lompat → Stop | |
| 13 | Play → Stop → Play lagi (tidak ada state bocor) | |
| 14 | Save project `.rbxl` | |
| 15 | Save As `.rbxlx` lalu reopen | |
| 16 | Export/import model `.rbxm` | |
| 17 | Autosave + reopen setelah aplikasi di-background/kill | |
| 18 | Buka file `.rbxl` dari Files app (SAF) | |

## Stabilitas

| Skenario | Hasil |
|---|---|
| 15 menit editing tanpa crash | |
| Background → foreground saat ada perubahan belum disimpan | |
| Rotasi saat drag gizmo | |
| Scene besar (contoh place dengan banyak part) | |
| Memori tidak terus naik selama Play/Stop berulang | |

## Definition of MVP done

- Semua alur 1–18 PASS tanpa keyboard.
- Tidak ada crash pada skenario stabilitas.
- Project yang disimpan bisa dibuka ulang oleh Rustudio dan (bila legal tersedia) Roblox Studio tanpa kehilangan data yang terlihat.
- Kegagalan yang tersisa tercatat di issue, bukan disembunyikan.
