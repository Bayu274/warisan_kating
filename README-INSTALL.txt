WARISAN KATING — MINIMAL INK SKETCHBOOK UI

Paket ini berisi lapisan UI baru untuk arah desain Minimal Ink Sketchbook.
Tidak ada dependency baru dan tidak ada service/model Firebase yang diubah.

FILE DI DALAM PAKET
- lib/core/theme.dart
  Design system baru: warna parchment, sage, terracotta, dan tipografi tulisan tangan.
- lib/app.dart
  Memasang tekstur kertas global di belakang seluruh route.
- lib/shared/widgets/sketchbook_widgets.dart
  Komponen tekstur kertas, kartu dengan outline tinta, dan edge navbar.
- lib/shared/widgets/item_card.dart
  Kartu produk bergaya potongan kertas dengan bingkai foto.
- lib/features/main_shell/screens/main_shell_screen.dart
  Navbar bawah kustom bergaya strip kertas.
- home_screen_sketchbook.patch
  Penambahan banner catatan di Home dan area unggah foto bergaya kertas pada Tambah Barang.

CARA MENERAPKAN DI WINDOWS / VS CODE
1. Pastikan project lokal sudah berada pada branch main terbaru.
2. Sebelum mengganti file, jalankan `git status`. Commit atau simpan dulu perubahan lokal yang belum selesai.
3. Extract isi ZIP langsung ke root folder project `warisan_kating` dan pilih Replace untuk file yang sudah ada.
4. Buka terminal VS Code di root project, lalu jalankan:
     git apply home_screen_sketchbook.patch
5. Format file yang berubah:
     dart format lib/core/theme.dart lib/app.dart lib/shared/widgets/sketchbook_widgets.dart lib/shared/widgets/item_card.dart lib/features/main_shell/screens/main_shell_screen.dart lib/features/home/screens/home_screen.dart lib/features/add_product/screens/add_product_screen.dart
6. Jalankan pemeriksaan:
     flutter pub get
     flutter analyze
     flutter run -d chrome

CATATAN
- Package `google_fonts` sudah digunakan oleh project, jadi tidak perlu menambah dependency.
- Tipografi memakai Patrick Hand untuk teks dan Caveat untuk heading.
- Latar kertas dibuat dengan CustomPainter ringan, bukan gambar besar, agar tidak menambah ukuran asset.
- Perubahan berfokus pada tampilan; Firebase, provider, model, routing, dan proses jual/barter/chat tidak diubah.
- Koneksi GitHub yang tersedia saat pembuatan paket hanya mengizinkan baca. Karena itu perubahan belum dipush ke branch `main`; file dalam ZIP diterapkan ke project lokalmu.
