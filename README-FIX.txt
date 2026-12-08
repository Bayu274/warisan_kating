WARISAN KATING — SKETCHBOOK VISUAL FIX (ANDROID FIRST)

Tujuan:
Memperjelas tekstur background sketchbook dan membuat kartu produk terlihat
seperti lembaran kertas/note, bukan kartu cokelat biasa.

File yang diganti:
lib/shared/widgets/sketchbook_widgets.dart

Cara pasang:
1. Tutup aplikasi yang sedang berjalan.
2. Backup file lama:
   Copy-Item lib/shared/widgets/sketchbook_widgets.dart lib/shared/widgets/sketchbook_widgets.dart.bak
3. Extract ZIP ini ke folder utama project D:\warisan_kating.
4. Izinkan Replace/Timpa file yang sama.
5. Jalankan aplikasi pada emulator Android atau HP:
   flutter pub get
   flutter run
   (atau pilih device Android di VS Code lalu tekan F5).

Catatan:
- Tidak mengubah Firebase, Provider, routing, service, model, atau data.
- Tidak membutuhkan package/dependency baru.
- Tekstur dibuat dengan CustomPainter agar ringan dan tidak menambah aset gambar besar.
- File ini hanya menggantikan satu widget visual; kartu produk yang sudah memakai
  SketchPaperCard otomatis memakai tampilan note yang lebih tegas.

Rollback:
Jika ingin kembali, tutup aplikasi lalu jalankan:
Copy-Item lib/shared/widgets/sketchbook_widgets.dart.bak lib/shared/widgets/sketchbook_widgets.dart -Force
