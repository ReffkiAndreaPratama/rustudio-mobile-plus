# Rustudio Mobile+ — Master Project Plan

**Nama kerja:** Rustudio Mobile+  
**Target:** Aplikasi pengembangan game Roblox alternatif untuk Android, touch-first, berbasis Rust  
**Platform utama:** Android; target awal **ARM64 (`arm64-v8a`)**  
**Bahasa utama:** Rust + **Luau**  
**Rendering:** **wgpu**, dengan backend Vulkan dan OpenGL ES yang didukung perangkat  
**Output:** **APK Android + source code lengkap + dokumentasi build**  
**Cakupan:** **MVP terlebih dahulu, kemudian pengembangan bertahap menuju full Roblox Studio alternative**  
**Lisensi fondasi:** **GPL-3.0-only**  
**Status dokumen:** Perencanaan; belum menyentuh kode atau memodifikasi repository  
**Tanggal pemeriksaan sumber:** 2026-12-10

---

## 1. Keputusan proyek

### 1.1 Pendekatan yang dipilih

**A. Dasar pengembangan: fork [Rustudio resmi](https://github.com/rustudio-org/rustudio), lalu kembangkan lapisan Android dan pengalaman mobile.**

Jangan membangun parser Roblox, Luau VM, renderer 3D, physics, project model, atau play runtime dari nol. Rustudio sudah memiliki fondasi yang relevan, antara lain:

- `rbx-dom` / `rbx_dom_weak`, `rbx_binary`, dan `rbx_xml` untuk data model dan serialisasi Roblox;
- Luau melalui `mlua` dengan dukungan Luau;
- rendering `wgpu`;
- physics `rapier3d`, dengan integrasi physics Rustudio;
- Explorer, Properties, Output, Asset Manager, script editor, terrain brushes, animation editor, move/scale/rotate, play testing, plugins, file sync, Team Create, dan layanan akun menurut README upstream;
- `crates/rustudio-android` dan build Android dalam workspace upstream;
- platform lain yang tidak perlu diblokir, tetapi Android menjadi fokus produk.

Komponen yang sudah tersedia **harus diaudit di checkout**, bukan diasumsikan hilang atau diasumsikan setara Roblox Studio. Klaim README upstream menjadi baseline yang perlu diuji, bukan bukti bahwa semua fitur sudah sempurna di Android.

### 1.2 Koreksi penting terhadap rencana awal

1. **Rustudio bukan Roblox Studio resmi.** Rustudio adalah proyek independen, tidak dibuat, disetujui, atau didukung oleh Roblox Corporation. Nama **Rustudio Mobile+** adalah nama kerja fork, bukan klaim produk resmi Roblox.
2. **Targetnya bukan membuat Roblox Player Android.** Fokusnya editor, project management, scripting, testing, dan authoring place; publishing hanya melalui API dan izin yang didukung.
3. **Android tidak perlu dibangun dari nol.** README upstream saat ini menyebut aplikasi Android native, Android 9+, ARM32/ARM64/x86_64, Vulkan, OpenGL ES, SAF, keyboard/mouse, touch UI, dan build APK. Verifikasi ulang revision checkout sebelum implementasi.
4. **Fork terpisah `GoyDevv/Rustudio-Android`, jika dirujuk, tidak menjadi sumber utama.** Sumber utama tetap `rustudio-org/rustudio`. Jangan menggabungkan semua fork secara buta.
5. **PR #132 bukan dasar asumsi “sudah merged”.** Saat dokumen ini dibuat, PR `rustudio-org/rustudio#132` yang direferensikan masih berstatus **open**. Fitur di PR perlu review, rebase, pengujian, dan persetujuan maintainer; upstream `main` sudah memiliki dukungan Android sehingga tidak semua perubahan fork diperlukan.
6. **Format file.** Target kompatibilitas mencakup place `.rbxl` dan `.rbxlx`, model `.rbxm` dan `.rbxmx`; project Rojo/Argon dan source synchronization dapat ditambahkan tanpa mengorbankan kompatibilitas file Roblox.
7. **“Full compatible” bukan klaim awal.** Kompatibilitas diukur per API, class, property, file fixture, plugin, dan workflow. `docs/ENGINE-GAPS.md` upstream harus menjadi checklist kekurangan engine, bukan diabaikan.

### 1.3 Keputusan scope

- **B. Hasil:** APK + source code; release source harus memenuhi GPL-3.0 dan attribution.
- **C. Scope:** full-featured Roblox Studio alternative sebagai arah jangka panjang; **MVP terlebih dahulu**, kemudian dikembangkan per subsistem.
- Android UI **tidak boleh hanya desktop UI yang diperkecil**. Layout harus touch-first, namun tetap mendukung landscape, keyboard eksternal, mouse/trackpad, precision controls, dan tablet.
- Pengeditan dan simulasi lokal menjadi prioritas. Roblox Cloud hanya untuk fitur resmi, diizinkan, dan terdokumentasi.
- Fitur pada section 6 adalah **target**, bukan klaim bahwa semuanya sudah tersedia atau setara Roblox Studio.

### 1.4 Sumber utama

- [Rustudio source](https://github.com/rustudio-org/rustudio)
- [Rustudio Android + iOS downloads](https://web.rustudio.org/mobile)
- [Rustudio web](https://web.rustudio.org)
- [Rustudio releases](https://github.com/rustudio-org/rustudio/releases)
- [Rustudio Android contribution PR #132](https://github.com/rustudio-org/rustudio/pull/132) — periksa status terbaru sebelum mengambil perubahan
- [Discontinued Android fork announcement](https://github.com/GoyDevv/Rustudio-Android) — bukan sumber utama

---

## 2. Visi dan definisi produk

Rustudio Mobile+ bertujuan membuat pengguna Android dapat melakukan pekerjaan utama pengembangan game Roblox langsung dari HP atau tablet:

- membuat project baru;
- membuat map dan dunia 3D;
- mengatur Part, Model, Terrain, dan objek lain;
- mengedit properti;
- menulis, memeriksa, dan menjalankan Luau;
- membuat UI game;
- mengatur NPC, karakter, dan interaksi;
- melakukan Play Test;
- menyimpan, membuka, mengimpor, dan mengekspor project;
- menggunakan asset, plugin, layanan Roblox yang kompatibel dan diizinkan.

### Prinsip pengembangan

1. **Reuse first.** Tidak membuat ulang fitur yang sudah berfungsi di Rustudio.
2. **Android-first, bukan Android-shrunk.** Fokus pada gesture, panel, keyboard, viewport, responsivitas, lifecycle, storage, dan performa mobile.
3. **Core portable.** Logic project dan DataModel tetap di Rust; lapisan Android hanya menangani platform concern.
4. **Compatibility harus diukur.** Round-trip, API behavior, visual difference, script compatibility, plugin compatibility, dan performa diuji terhadap referensi Roblox Studio bila legal dan tersedia.
5. **Local-first.** Tidak mengirim seluruh pekerjaan ke server; cloud hanya saat pengguna meminta atau fitur memerlukannya.
6. **Reversible changes.** Operasi editing memiliki undo/redo; operasi publish, overwrite, delete, atau cloud changes perlu konfirmasi sesuai tingkat risiko.
7. **Honest status.** Fitur bertahap diberi label; tidak mengklaim “done” sebelum test benar-benar dijalankan.

---

## 3. Teknologi dan open-source stack

| Area | Komponen | Peran | Kebijakan |
|---|---|---|---|
| Core app | **Rust** | DataModel, project management, editor logic, Android integration | Reuse Rustudio |
| Scripting | **Luau** | Script, LocalScript, ModuleScript, runtime | Reuse VM terintegrasi; periksa versi/API coverage |
| Rendering | **wgpu** | 3D viewport, renderer, materials, terrain, UI rendering | Reuse renderer; optimasi Android tanpa mengubah hasil desktop |
| UI | **egui + egui_dock** | Toolbar, panel, property editor, dialogs, touch adaptation | Bangun layout mobile baru; jangan hapus desktop |
| Physics | **Rapier3D + Rustudio physics** | Collision, rigid body, character, simulation | Reuse; verifikasi parity dan stabilitas mobile |
| Data model | **rbx-dom / rbx_dom_weak** | Instance, properties, references, attributes, tags | Reuse |
| Serialization | **rbx_binary + rbx_xml** | `.rbxl`, `.rbxlx`, `.rbxm`, `.rbxmx` | Reuse; test round-trip dan unknown-property preservation |
| Android | **NativeActivity/android-activity + Rustudio Android** | Lifecycle, rendering, input, SAF, permissions | Keep Android-specific code isolated |
| Project workflow | **Rojo/Argon-style sync** | Folder source, scripts, source control | Optional integration, bukan pengganti Roblox place |
| Assets | Rustudio Asset Manager + Toolbox | Local asset, Creator Store, inventory | Check API and license/terms |
| Plugins | Rustudio plugin runtime | Studio plugin compatibility, permissions | Audit Android restrictions and plugin sandbox |
| Cloud | Rustudio account + Roblox supported APIs | Login, open/save, publish, DataStore, Team Create | Only official supported/permitted endpoints |
| Testing | Rust tests + Android instrumentation + Luau tests + benchmarks | Regression, compatibility, performance | Required before claiming complete |

### Requirements build Android

Menurut README upstream saat ini, build Android membutuhkan:

- Rust **1.95+**;
- Android SDK **35**;
- Android NDK **27**;
- JDK **17**;
- Android target ARM64 utama; target ARM32, x86_64, atau universal hanya bila diuji;
- GPU Vulkan atau OpenGL ES; performa dan feature support bergantung driver perangkat.

Script upstream `tools/android/build-apk.sh` tersedia; contoh varian upstream mencakup `--arm64`, `--arm32`, `--x86_64`, `--universal`. Verifikasi flag terhadap revision checkout. Jangan menjalankan build production tanpa signing, artifact checks, dan license checks.

---

## 4. Arsitektur aplikasi

```text
RUSTUDIO MOBILE+ — ANDROID NATIVE APPLICATION

┌──────────────────────────────────────────────┐
│ Mobile Interface                             │
│ Toolbar · Panels · Touch · Virtual Cursor    │
│ Responsive layout · Theme · Accessibility    │
└──────────────────────┬───────────────────────┘
                       │ commands / queries
┌──────────────────────▼───────────────────────┐
│ Editor System                                │
│ Explorer · Properties · Gizmos · Selection   │
│ Undo/Redo · Multi-select · Command Palette   │
└──────────────────────┬───────────────────────┘
                       │ mutate DataModel
┌──────────────────────▼───────────────────────┐
│ Rustudio Engine                              │
│ Rust · Luau VM · wgpu · Physics · rbx-dom    │
│ Rendering · Simulation · Play · Plugins      │
└──────────┬──────────────────────┬────────────┘
           │                      │
┌──────────▼───────────┐ ┌────────▼────────────┐
│ Project System       │ │ Asset System        │
│ Open/Save/Autosave   │ │ Local · Toolbox     │
│ RBXL/RBXLX/RBXM/RBXMX│ │ Models · Textures   │
│ Recovery · Templates │ │ Audio · Plugins     │
└──────────┬───────────┘ └────────┬────────────┘
           │                      │
┌──────────▼──────────────────────▼────────────┐
│ Android Native Layer                         │
│ NativeActivity · Lifecycle · SAF · Sensors   │
│ Touch/Mouse/Keyboard · Display/Safe Insets   │
│ APK · ARM64 · Vulkan · GLES · Secure storage │
└──────────────────────────────────────────────┘
```

### Alur kerja data

1. UI mengirimkan perintah ke editor, bukan mengubah renderer secara sepihak.
2. Editor memvalidasi perintah dan mengubah DataModel dalam transaksi; perubahan dicatat untuk undo/redo.
3. Renderer memperbarui viewport dari DataModel.
4. Luau runtime membaca/mengubah DataModel saat simulasi sesuai API Roblox/Rustudio.
5. Physics menghitung simulasi play test; stop mengembalikan atau membersihkan state editing sesuai semantik Roblox.
6. Project system menyimpan perubahan secara atomik, membuat backup/autosave, dan mencegah corruption.
7. Android layer menangani input, lifecycle, file picker, permissions, safe areas, keyboard, rendering surface, dan device constraints.

### Batas modul yang disarankan

```text
crates/
  rustudio-android/          # Android lifecycle, rendering surface, SAF, secure storage
  rustudio-core/             # reusable engine/core integration
  rustudio-mobile/           # Android-only UI and mobile interaction layer
src/
  panels/                    # existing panels + mobile adaptation
  editor/                    # existing editor tools + touch gestures
  project/                   # project serialization and recovery
```

Nama folder adalah **usulan**, bukan perubahan yang sudah dilakukan. Sesuaikan dengan struktur upstream; hindari membuat engine tandingan.

### Project repository yang baru

1. Fork `rustudio-org/rustudio`, pertahankan copyright, LICENSE, `CREDITS.md`, vendor licenses, dan attribution.
2. Kembangkan di branch terpisah, pin base commit upstream.
3. Catat semua perubahan secara eksplisit untuk persyaratan GPL.
4. Gunakan directory terpisah untuk fork; **jangan clone di dalam repository Documents yang sudah memiliki perubahan user**.
5. Jangan menyentuh perubahan repository lain; jangan overwrite, reset, checkout, commit, atau format file yang bukan scope task.

---

## 5. Desain antarmuka Android

### 5.1 Workspace utama

- Viewport besar menjadi area utama.
- Toolbar mengambang ringan; action penting tetap terlihat.
- Floating Explorer, Properties, Output, Toolbox; panel dapat dibuka/ditutup, di-dock, di-snap, dan diubah ukurannya.
- Bottom sheet untuk action cepat dan context menu pada ruang kecil.
- Tab script dan panel project dapat berpindah tanpa kehilangan state.
- Landscape diprioritaskan untuk editing serius; portrait tetap didukung untuk task ringan.
- Dark dan light theme; safe insets/cutout; keyboard visible; responsive font scale.
- Undo/redo, Play/Stop, selection mode, transform tools, camera tools, insert object, search selalu mudah dijangkau.
- Custom toolbar dan shortcut eksternal keyboard tidak boleh menimpa shortcut sistem Android tanpa review.

### 5.2 Explorer dan Properties

- Floating panel, bukan panel yang memakan seluruh layar.
- Explorer: hierarchy, insert, rename, duplicate, delete, search, expand/collapse, multi-select, drag-and-drop, context menu.
- Properties: search, common properties, advanced editors, attributes, tags, invalid-value handling, multi-selection.
- Touch target memenuhi accessibility minimum; scroll area dan nested scroll harus diuji.
- Keyboard editing dan clipboard harus kompatibel dengan keyboard eksternal dan virtual keyboard.

### 5.3 Script Editor

- Syntax highlighting Luau.
- Autocomplete/code completion sesuai dukungan upstream.
- Error diagnostics, find/replace, multi-tab, line numbers, indentation, output/runtime errors.
- Luau type checking sesuai dukungan.
- Virtual keyboard + hardware keyboard; shortcuts; cursor control; font scale; readable output.
- Jangan mengeksekusi kode sembarang dari file/project tanpa perlakuan scripting Roblox/Luau yang benar; plugin permission tetap diperlukan.

### 5.4 Gesture dan kontrol sentuh

| Gesture | Fungsi |
|---|---|
| Satu jari | Select / interact |
| Dua jari | Orbit camera |
| Pinch | Zoom |
| Drag gizmo | Transform object |
| Long press | Context menu |
| Double tap object | Focus object |
| Virtual cursor | Kontrol presisi |
| Keyboard eksternal | Shortcut editor |
| Pinch/drag combination | Pan/zoom sesuai mode kamera |

**Transform tools:** Move, Scale, Rotate; multi-select; snap to grid; pivot editing; collision/Anchored; material/color.  
**Kamera:** orbit, pan, zoom, focus, reset; konflik gesture dengan editing harus diuji.  
**Virtual keyboard/cursor:** jangan menghalangi viewport; izinkan presisi dan pembatalan.  
**Undo/redo:** operasi transform, insert/delete, rename, property, script edit, terrain, dan multi-select harus memiliki semantik yang konsisten.  
**Cancellation:** gesture yang terganggu lifecycle/surface change tidak boleh meninggalkan transform parsial.

---

## 6. Rencana fitur lengkap — 12 subsistem

### 01. Project Management

**Core**

- Create project.
- Open existing project.
- Save / Save As.
- Autosave dan recovery.
- Recent projects.
- Project templates.
- Folder management.
- Import/export `.rbxl`, `.rbxlx`, `.rbxm`, `.rbxmx`.
- Atomic writes, backup, conflict detection, error reporting.
- Android SAF file picker; content URI handling; no assumption raw `/sdcard` access.

### 02. 3D Editor

- Insert Part, Sphere, Cylinder, Wedge.
- MeshPart dan Union sesuai dukungan engine.
- Move, Scale, Rotate.
- Multi-select.
- Duplicate dan Delete.
- Snap to grid.
- Pivot editing.
- Collision dan Anchored.
- Material dan Color editor.
- Lighting dan Atmosphere.
- Camera and workspace navigation.
- Part properties dan object insertion harus bekerja tanpa keyboard.

### 03. Explorer

- Hierarchy Workspace dan service relevan.
- Insert object.
- Rename.
- Duplicate.
- Delete.
- Drag-and-drop.
- Search.
- Expand/collapse.
- Multi-selection.
- Context menu.

### 04. Properties

- Position, Size, Orientation.
- CFrame.
- Color3 dan BrickColor.
- Transparency.
- Reflectance.
- Material.
- Attributes.
- Tags.
- Property search.
- Advanced property editors.
- Validation, units, reset/default, copy/paste, undo/redo.

### 05. Luau Script Editor

**Core**

- Script, LocalScript, ModuleScript.
- Syntax highlighting.
- Autocomplete.
- Code completion.
- Error diagnostics.
- Find/Replace.
- Multi-tab editor.
- Line numbers.
- Indentation.
- Output dan debugging.
- Luau type checking sesuai dukungan.
- Runtime error location dan stack trace.
- Script backup/autosave dan safe recovery.

### 06. Terrain Editor

- Generate terrain.
- Sculpt.
- Smooth.
- Paint.
- Fill.
- Water.
- Terrain material.
- Brush size dan strength.
- Touch-friendly brush controls; undo; memory/performance budgets; renderer parity checks.

### 07. UI Editor

- ScreenGui.
- Frame.
- TextLabel.
- TextButton.
- ImageLabel.
- ImageButton.
- UIListLayout.
- UIGridLayout.
- UIGradient.
- UICorner.
- UIStroke.
- AnchorPoint.
- Position dan Size editor.
- 2D visual gizmos.
- Device Simulator; safe areas; aspect ratio; responsive layout; in-game mobile vs desktop preview.

### 08. Play Testing

**Core**

- Play.
- Stop.
- Pause.
- Server/client simulation.
- Multi-client testing.
- Character spawning.
- Physics.
- Camera.
- Touch controls.
- Output dan runtime errors.
- Restore editing state setelah stop; cleanup spawned instances/plugins/scripts; repeated play cycles tanpa state leakage.

### 09. Asset Manager dan Toolbox

- Local assets.
- Model browser.
- Meshes.
- Images.
- Audio.
- Inventory.
- Creator Store integration.
- Asset preview.
- Asset import.
- License checks; safe file type; failed download recovery; cache management; offline behavior.

### 10. Plugin System

- Plugin discovery.
- Install plugin.
- Enable/disable.
- Plugin permissions.
- Plugin settings.
- Local plugin management.
- Plugin compatibility checks.
- Android sandbox/file/network restrictions review; no privileged token leakage; update/version checks.

### 11. Roblox Cloud Integration

- Account authorization.
- Open cloud places.
- Save to Roblox.
- Publish places.
- Experience selection.
- Group experiences.
- Team Create.
- DataStore integration.
- Only APIs supported by Roblox and permitted for this application; no private endpoints, no bypassing account permissions, no publishing test content accidentally.

### 12. Advanced Development

- Animation Editor.
- Rig Builder.
- NPC workflow.
- Character tools.
- Lighting controls.
- MicroProfiler.
- Device Simulator.
- AI Assistant.
- MCP server.
- Rojo/Argon file synchronization.

---

## 7. Roadmap bertahap

### Phase 0 — Baseline, verifikasi, dan persiapan fork

**Tujuan:** memastikan fondasi Android yang sudah ada benar-benar berjalan dan membuat peta kekurangan sebelum menambah fitur.

**Pekerjaan**

- [ ] Buat fork dan branch; pin commit upstream.
- [ ] Baca `AGENTS.md`, `docs/DEVELOPING.md`, Android build docs, `docs/ENGINE-GAPS.md`, dan `docs/UI-PARITY.md`.
- [ ] Inventory modul dan fitur yang sudah ada; tandai “available”, “partial”, “broken on Android”, “missing”, “unknown”; jangan menyebut semua missing sebelum audit.
- [ ] Build desktop baseline dan Android APK dari source.
- [ ] Build ARM64; verifikasi Vulkan/GLES, rendering, touch, keyboard, lifecycle, SAF, file open/save, Play/Stop.
- [ ] Siapkan test device Android ARM64 fisik; tambahkan emulator dan tablet bila memungkinkan; catat OS, GPU, RAM, renderer, resolution, orientation.
- [ ] Jalankan test baseline; simpan failure yang pre-existing secara terpisah.
- [ ] Tetapkan versioning, app ID/name, signing key strategy, CI, artifact checks, attribution, GPL source distribution, dan privacy/security notes.
- [ ] Buat sample place dan model legal untuk testing; test round-trip file tanpa merusak original.
- [ ] Tetapkan performance baseline pada empty scene, medium scene, large scene, dan typical place.

**Exit criteria:** build Android dapat direproduksi; baseline test results tercatat; daftar kekurangan diprioritaskan; tidak ada perubahan produk sebelum scope disetujui.

### Phase 1 — Android touch-first MVP

**Tujuan:** workflow pembuatan game dasar yang nyaman di HP, bukan sekadar desktop dikecilkan.

**Scope minimum**

- [ ] Create/open/save/save-as project; autosave + recovery.
- [ ] New blank template; perhaps basic platformer/obby template setelah baseline.
- [ ] Insert Part, Sphere, Cylinder, Wedge; insert Model; delete/duplicate; rename.
- [ ] Explorer hierarchy, search, selection, multi-select, expand/collapse.
- [ ] Properties inti: Position, Size, Orientation, CFrame, Color3, Material, Transparency, Anchored, Collision; attributes dan tags bila sudah tersedia.
- [ ] Move/Scale/Rotate; touch + gizmo; snap; undo/redo; camera orbit/pan/zoom/focus.
- [ ] Script/Script editor: LocalScript/Script/ModuleScript; syntax; autocomplete basic; output; runtime errors.
- [ ] ScreenGui + basic Frame/TextLabel/TextButton; UI preview basic.
- [ ] Play/Stop; physics basic; character; touch controls; repeated cycles.
- [ ] Responsive portrait/landscape; floating panels; safe insets; virtual keyboard; virtual cursor; external keyboard.
- [ ] `.rbxl`/`.rbxlx` import/export; `.rbxm`/`.rbxmx` model import/export; preserve unknown data where supported.
- [ ] `.rbxl` output verification: reopen in Rustudio; optionally reopen in official Roblox Studio in legal reference environment; verify nothing obvious is lost.

**Exit criteria**

- User dapat membuat map sederhana, menambah Part/Model, mengedit transform + properties, menulis Luau, membuat UI dasar, Play/Stop, dan menyimpan/mengekspor/reopen project di HP.
- Operasi utama dapat dilakukan touch-only; keyboard tidak wajib.
- Undo/redo dan autosave diuji setelah rotation, backgrounding, process kill, low memory, rendering surface recreation, dan interrupted save.
- No regression pada test baseline; APK + source dapat dibangun dari clean clone.

### Phase 2 — Reliability, mobile UX, compatibility

- [ ] Performance profiling CPU/GPU/memory; render scale; shadows/postfx controls; low-end presets; thermal/battery testing.
- [ ] Large-place loading; streaming/memory strategy; stable rendering restart; long session recovery.
- [ ] Better Luau diagnostics, autocomplete, code navigation, debugging, type checking.
- [ ] Property editors lengkap; CFrame; BrickColor; Attributes; Tags; advanced types; multi-edit.
- [ ] Asset Manager; mesh/image/audio import; texture/material; safe file URIs; cache; license notices.
- [ ] Project folder/Rojo/Argon sync; source-control-friendly workflows; conflict handling.
- [ ] Toolbox/Creator Store; preview; inventory; local asset; offline.
- [ ] UI editor expanded; layouts; UIGradient/UICorner/UIStroke; responsive preview; 2D gizmos.
- [ ] Animation basic/advanced; rig; NPC; character; lighting; atmosphere.
- [ ] Plugin compatibility matrix; permissions; mobile adaptation; Creator Store plugin testing.
- [ ] Android packaging hardening; optional extra ABIs; split/universal APK strategy; updates; checksums; signing verification; SBOM; crash reporting opt-in.
- [ ] Accessibility; localization Indonesia + English; themes; safe area; font scale; screen reader evaluation.

### Phase 3 — Full-featured expansion

- [ ] Terrain complete; sculpt/smooth/paint/fill/water; materials; performance; terrain serialization.
- [ ] MeshPart/Union and other geometry sesuai dukungan upstream.
- [ ] Advanced Luau VM/API coverage; Roblox API gap burn-down; engine parity tests; plugin ecosystem.
- [ ] Full Play Testing; server/client; multi-client; team workflow; character tools; networking; replication; authority; simulation controls.
- [ ] Roblox Cloud; open/save/publish; experience/group selection; DataStore; Team Create; asset cloud; permissions; safe publishing workflows.
- [ ] Animation Editor; MicroProfiler; Device Simulator; debugger; AI Assistant; MCP; advanced rigging; NPC workflow.
- [ ] Full Roblox Studio alternative **hanya diklaim bila checklist kompatibilitas teruji**, bukan berdasarkan jumlah fitur target.

### Roadmap ringkas

| Milestone | Output | Gate |
|---|---|---|
| M0 Baseline | Fork + reproducible Android build + gap inventory | Build/test baseline hijau atau failure dicatat |
| M1 Android MVP | Touch-first create/edit/script/test/save + Roblox place/model files | User scenario E2E di HP |
| M2 Reliability | Recovery, performance, assets, UI, advanced props, sync | Regression + device + large scene tests |
| M3 Expansion | Terrain, animation, plugins, multi-client, cloud | Subsystem acceptance + security + legal review |
| M4 Full parity | Broad Roblox Studio compatibility | Evidence per subsistem, not marketing checklist |

---

## 8. Matriks acceptance per subsistem

| Subsistem | Kriteria minimum sebelum dikatakan selesai |
|---|---|
| Project | Create/open/save-as/save/reopen/autosave/recovery; `.rbxl`, `.rbxlx`, `.rbxm`, `.rbxmx` tested; no silent data loss; atomic output |
| 3D Editor | Insert/edit/transform/duplicate/delete/multi-select/snap; gizmo accuracy; undo/redo; render + physics collision match property |
| Explorer | Hierarchy/rename/drag/search/multi-select/context menu; reference preservation; invalid operations rejected safely |
| Properties | Correct type/unit/validation; undo; multi-select; unknown property preservation; no crash on invalid input |
| Luau | Script types; run/stop; output; diagnostics; module/remote semantics sesuai scope; no leaked runtime state; failure tests |
| Terrain | Brush stroke undo; materials; serialization; renderer; memory; tested brush sizes/strength |
| UI | Correct hierarchy/properties; layout; responsive preview; safe areas; render + interaction; no viewport conflicts |
| Play Testing | Play/pause/stop; server/client; physics; character; output; state restoration; repeated runs; crash isolation |
| Assets | Import type validation; preview; project-relative path; cache; failed download; license; no secret leakage |
| Plugins | Sandbox; permissions; enable/disable; persistence; incompatible-plugin handling; no token exposure |
| Cloud | Authorization; least privilege; account/place selection; conflict; save/publish confirmation; official API; test sandbox; no production accidental publish |
| Android | Lifecycle; rendering recreation; SAF; safe insets; touch/mouse/keyboard; rotation; offline; low memory; process recovery; signed APK |
| Build/Release | Clean clone; CI; tests; APK signature/alignment; correct ABI; version; checksums; license/source; release notes |

---

## 9. Testing strategy

### Unit tests

- DataModel insert/rename/duplicate/delete; parent/child safety; references; CFrame; Color3; properties; attributes; tags.
- Undo/redo transactions; failed operation rollback; nested operation; play-test state restoration.
- Validation; malformed input; unknown classes/properties; version compatibility; cycles; permissions.
- Serialization round-trip; preservation; unknown fields; IDs/references; binary vs XML; error recovery.
- Luau helper/runtime tests; API behavior; module semantics; error diagnostics.
- Physics smoke tests; deterministic basic cases; cleanup.

### Integration tests

- Editor command → DataModel → renderer/physics update.
- Script reads/writes instance; output/error; stop cleanup.
- Save → reopen; export → reimport; place → model; project recovery.
- Android SAF save/open; URI permission persistence; invalid URI; read-only; insufficient space; cancelled picker.
- Rendering surface create/destroy/recreate; rotation; backgrounding/foregrounding; resize; renderer backend.
- Cloud tests only against safe test account and test place; no production side effects.

### Android device matrix

- **Required:** one low-end ARM64 phone; one mid-range ARM64 phone; one tablet; one emulator optional.
- Physical keyboard + mouse/trackpad; virtual keyboard; touch only; landscape + portrait; dark + light.
- Vulkan + GLES; supported rendering fallback; driver differences.
- Android versions oldest supported through current; display cutout; notch; safe areas; keyboard insets; font scaling.
- Low memory; process kill; battery; thermal; interrupted network; interrupted file operation; storage pressure.
- ARM32/x86_64 only if advertised as supported and tested.

### Compatibility tests

- Legally sourced `.rbxl`, `.rbxlx`, `.rbxm`, `.rbxmx` fixtures.
- Simple Part, Model, Script, LocalScript, ModuleScript, ScreenGui, Terrain, MeshPart, animation, attributes, tags, lighting, workspace properties.
- Reopen in Rustudio and official Roblox Studio reference when permitted.
- Script API checklist per class/method/event/property; output vs Studio reference; rendering screenshots per scene.
- Plugin checklist per plugin API; known incompatible plugins documented rather than hidden.
- No claim full compatibility from a small smoke test.

### Performance tests

Measure baseline before setting numeric targets; don't invent a “smooth” claim. Track:

- cold startup; project open; first render; frame time/FPS; input latency; gizmo responsiveness; script editor responsiveness;
- CPU; GPU; RAM; allocations; render scale; shadows; postfx; draw calls; scene size; script count;
- save time; autosave hitch; terrain brush hitch; asset import; play startup; stop restore; multi-client.

### CI checks

- `cargo fmt`, `cargo clippy`, unit + integration tests; Rust target checks.
- Android build; APK alignment/signature; native `.so` checks; ABI checks; license checks; vendor checks.
- No secrets in logs/artifacts; no proprietary SDK; no accidental test token; no test project containing private user data.
- Source artifact + APK artifact + checksums + release notes + SBOM + attribution.

---

## 10. Android technical checklist

- **Packaging:** app ID; app name; icons; versionCode/versionName; signing debug/release; keystore protection; upgrade path.
- **Build:** SDK 35; NDK 27; JDK 17; Rust target `aarch64-linux-android`; linker; Gradle-free upstream script or generated Gradle path verified.
- **Rendering:** NativeActivity; surface create/destroy; Vulkan/GLES selection; fallback; render thread; pause/resume; orientation; render scale; GPU memory recovery.
- **Input:** multi-touch; gesture arbitration; pinch/orbit; stylus optional; mouse; trackpad; hardware keyboard; shortcuts; virtual keyboard; clipboard; safe insets.
- **Lifecycle:** pause; resume; focus; orientation; split-screen; keyboard; background; kill; restart; autosave; rendering resources; audio; network.
- **Storage:** SAF; content URI; persisted permissions; read/write; document picker; media; cache; app-private files; project folder; no raw external storage assumption.
- **Security:** secure session storage; no `.ROBLOSECURITY` in logs/repo/backups; no arbitrary token upload; minimum permissions; sandboxed plugins; trusted assets; safe deserialization; no hidden telemetry.
- **Distribution:** signed APK; `arm64-v8a`; optional `armeabi-v7a`, `x86_64`, `x86`, universal only when tested; checksums; release source; license; modification notice; versioned changelog.
- **Roblox:** verify current terms for cloud APIs, Creator Store, Studio content, plugins, assets, publishing, Team Create, DataStores; no claim of affiliation.

---

## 11. Keamanan, privasi, dan legal

### Open source licensing

- Fondasi upstream **GPL-3.0-only**; fork dan derivative works harus memenuhi GPL, mempertahankan copyright/license, memberi notice perubahan, dan menyediakan source code sesuai ketentuan.
- Release **APK + complete corresponding source**; include LICENSE, CREDITS, vendor licenses, build instructions, dependency versions/lockfile, source revision, and statement of modifications.
- Komponen vendor mungkin memiliki lisensi sendiri; jangan menyatakan semuanya MIT atau melepas vendor notices.
- Komponen lain hanya dapat digabung bila lisensi kompatibel; review legal sebelum distribusi.
- Nama produk Rustudio Mobile+ bukan berarti endorsement; check trademark sebelum nama publik.

### Roblox compatibility dan trademarks

- Rustudio independent; not made, endorsed, supported by Roblox Corporation.
- “Roblox”, “Roblox Studio”, dan nama produk lain adalah trademark pemiliknya. Deskripsi kompatibilitas tidak boleh menyiratkan afiliasi atau kesetaraan penuh.
- Jangan redistribute proprietary Roblox Studio binaries/content. Built-in content yang diunduh Rustudio dari CDN Roblox harus tetap di luar repo APK kecuali redistribution secara eksplisit diizinkan; periksa terms.
- Jangan memakai private API, credential sharing, access-control bypass, scraping private content, atau endpoint tidak resmi. Hanya API resmi dan permission akun yang diizinkan.
- Asset/Creator Store licensing harus dicek per asset; kompatibilitas format tidak berarti izin mendistribusikan konten.
- Plugin sandbox dan permission model harus mencegah plugin membaca token akun atau file di luar scope.

### Privacy dan safety

- Data project lokal tetap lokal kecuali pengguna meminta cloud sync/publish atau fitur membutuhkannya; jelaskan data yang dikirim.
- Autosave/recovery harus menyimpan konten project, bukan secret; jangan memasukkan `.ROBLOSECURITY`, API key, signing key, atau private cloud token ke project/log.
- Session token hanya disimpan di secure platform storage bila perlu; rotate jika pernah terexpose; jangan print token di test/debug output.
- Crash reports, analytics, telemetry, update checks, cloud relay, AI provider harus opt-in atau transparently documented; kirim data minimum.
- Saat user mempublish atau overwrite cloud project, tampilkan destination, experience/group, changes, conflict, dan konfirmasi; jangan auto-publish production.
- Saat user menghapus/overwrite file atau instance, gunakan confirmation untuk operasi high-risk; local editing tetap mudah di-undo bila memungkinkan.

---

## 12. KPI dan kriteria kesuksesan

Target numerik performa **ditetapkan setelah baseline pada perangkat uji**, bukan diasumsikan. KPI yang dilacak:

- Percentage core scenarios completed touch-only.
- Percentage workflows completed with portrait + landscape; keyboard + no keyboard; phone + tablet.
- Core task completion time vs Roblox Studio reference dan vs Rustudio desktop baseline.
- Crash-free sessions; ANR rate; rendering restart recovery; project recovery success.
- Save/export reliability; reopen reliability; round-trip data preservation; corrupted-write incidents.
- Feature checklist status per subsistem: available/partial/broken/missing/unknown.
- Luau API coverage; Roblox class/property coverage; rendering parity; plugin compatibility percentage with tested denominator.
- Startup, frame time, input latency, memory, thermal, battery; low-end device performance.
- User test findings: discoverability, accidental actions, undo confidence, panel usability, keyboard occlusion, viewport accuracy.
- Build reproducibility; release artifact checks; source/license completeness.

---

## 13. Risiko dan mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Scope terlalu besar | Fitur tidak selesai | MVP gates; prioritas; reuse upstream; burn-down per subsistem |
| Upstream berubah | Conflict/rework | Pin commit; small PRs; track upstream; test baseline; isolated mobile layer |
| Android sudah parsial di upstream | Membangun duplikat | Audit actual checkout; inventory; use upstream Android; only add missing |
| PR fork berisi perubahan besar | Break upstream | Review selective cherry-pick; check proprietary removal; rebase; test; no blind merge |
| Touch UX buruk | App tidak nyaman | Touch-only testing; gesture arbitration; responsive panels; tablet + phone; accessibility |
| Device fragmentation | Crash/render issue | ARM64 first; device matrix; Vulkan/GLES testing; render scale; safe fallback; logs |
| Memory/performance | OOM/frame drop/thermal | Large scene tests; render budgets; streaming; low-end preset; profiling; background cleanup |
| Luau/Roblox API gap | Scripts incompatible | Engine-gap list; API tests; honest compatibility matrix; plugin checks; no overclaim |
| Serialization data loss | Corrupt/lossy project | Round-trip fixtures; preserve unknown; atomic save; backups; recovery; no silent fallback |
| Save interrupted | Corrupt project | Temporary file + atomic rename; checksum; backup; recovery; Android SAF limitations tested |
| Roblox legal/ToS restriction | Can't publish/ship feature | Official APIs only; legal review; permission checks; no private endpoints; remove feature if blocked |
| GPL obligations | Legal risk | Preserve notices; source release; modification notice; vendor licenses; build instructions; legal review |
| Roblox trademarks | Legal risk | Independent naming; no false endorsement; no proprietary content copying |
| Cloud/account security | Token leakage | Secure storage; least privilege; no logs; confirmation; test sandbox; revocation |
| Plugin unsafe code | Device/account compromise | Sandbox; permissions; trust; plugin review; safe defaults; update checks |
| Lifecycle interruption | Lost work/render failure | Autosave; process recovery; pause handling; rendering recreation; testing kill/rotation |
| Tests not run | False “done” | Required test report; mark unverified; keep failing honest test; no shortcut |

---

## 14. Release checklist

- [ ] Clean clone build from documented source revision.
- [ ] Unit, integration, Android, Luau, round-trip, regression tests run; failures reported honestly.
- [ ] Device tests and performance tests run on supported devices; no unverified claims.
- [ ] MVP scenarios E2E tested touch-only, keyboard, external mouse, portrait, landscape, phone, tablet.
- [ ] `.rbxl`, `.rbxlx`, `.rbxm`, `.rbxmx`, Luau project fixtures verified.
- [ ] Autosave/recovery; project backup; atomic saving; invalid file; read-only; disk-full scenarios.
- [ ] Lifecycle; SAF; permissions; rendering recreation; process kill; orientation; keyboard; safe insets.
- [ ] Account/session secrets checked; no secrets in repo/logs/artifacts; permissions minimized.
- [ ] Signed APK; correct ABI; alignment; signature; checksums; version; artifact naming.
- [ ] APK + complete corresponding source + build instructions + release notes.
- [ ] GPL-3.0-only; copyright; modifications; CREDITS; vendor licenses; SBOM; third-party notices.
- [ ] Roblox independence; no endorsement; asset licensing; terms check; cloud test sandbox; no accidental production publish.
- [ ] Known gaps and regressions documented; not hidden; versioned changelog.
- [ ] Rollback/update/uninstall plan; backup format compatibility; user data preservation.

---

## 15. Keputusan yang perlu dikonfirmasi sebelum implementasi

Rencana ini mencatat pilihan dari instruksi sebelumnya:

- **A. Dasar:** fork Rustudio resmi — **direkomendasikan**.
- **B. Output:** APK + source — **dipilih**.
- **C. Scope:** full-featured alternative sebagai tujuan, **MVP first** sebagai cara eksekusi — **dipilih**.

Perlu konfirmasi teknis singkat sebelum Phase 0:

1. **Target perangkat pertama:** ARM64 phone, tablet, atau keduanya; OS minimum; rendering backend.
2. **Nama aplikasi + app ID + repository**; license attribution owner untuk modifikasi fork.
3. **Release channel pertama:** GitHub Releases, sideloaded APK, F-Droid, Play Store, atau internal testing.
4. **Roblox Cloud scope pertama:** local-only MVP vs open/save/publish vs Team Create; test account; permissions.
5. **Plugin scope pertama:** local plugins only vs Creator Store; compatibility checklist.
6. **Minimum language/content:** Bahasa Indonesia + English; theme; accessibility requirements.
7. **Supported file scope:** place/model only vs Rojo/Argon project folder + cloud assets.

---

## 16. Langkah berikutnya setelah perencanaan

1. Pilih working directory terpisah dan clone/fork `rustudio-org/rustudio`.
2. Pin base commit; create feature branch; read repo `AGENTS.md`.
3. Reproduce clean **desktop** baseline dan **Android ARM64** APK.
4. Generate `gap-inventory.md` dari checklist di dokumen ini, dengan status **unknown** sampai diuji.
5. Implementasi perubahan kecil pertama hanya setelah MVP scope dan test scenario disetujui.
6. Jalankan test yang relevan; report actual commands, results, artifacts, dan remaining gaps.

**Tidak ada kode project yang dibuat, kode upstream yang diubah, APK yang diklaim selesai, atau test yang diklaim dijalankan sebagai bagian pembuatan dokumen ini.**
