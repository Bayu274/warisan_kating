# Warisan Kating

> Platform jual-beli, pinjam, & barter barang kebutuhan kuliah antar mahasiswa — dibangun dengan Flutter + Firebase.

## 📱 Deskripsi

**Warisan Kating** adalah aplikasi mobile marketplace & barter mikro yang memudahkan mahasiswa menjual murah, mewariskan, meminjamkan, atau menukar barang perkuliahan (buku diktat, jas lab, alat praktikum, elektronik, pakaian, dll.) dengan privasi chat langsung di dalam aplikasi.

## ✨ 3 Fitur Utama

### 1. 📦 Listing & Pencarian Barang Terintegrasi Kamera
Pasang barang dengan jenis penawaran **Jual**, **Barter**, **Gratis**, atau **Pinjam**, lengkap dengan foto dari kamera/galeri. Foto otomatis dikompresi ke **≤ 300 KB** dan disimpan sebagai data URI terkompresi di Firestore secara default agar tetap gratis di Firebase Spark Plan (tanpa wajib Blaze). Dilengkapi filter kategori dinamis dan pencarian real-time.

### 2. 💬 In-App Chat Real-Time & Sistem Barter
Obrolan langsung antara pembeli dan penjual melalui Firestore subcollection (`chats/{chatId}/messages`) dengan auto-scroll untuk negosiasi & janji COD kampus. Pengguna juga dapat mengajukan barter dari halaman detail barang dan mengelola statusnya (`pending → accepted / rejected → completed`) di halaman **Permintaan Barter**.

### 3. 🔔 Wishlist & Notifikasi Cerdas
Simpan barang favorit ke daftar **Wishlist** dan daftarkan **Pantau Kata Kunci** (misal `"Jas Lab"` atau `"Kalkulus"`). Aplikasi otomatis mencocokkan kata kunci tersebut dengan barang yang tersedia dan menampilkan badge/notifikasi cerdas. Didukung **Firebase Authentication** (Email/Password) beserta **Mode Demo** serta manajemen profil mahasiswa.

## 🏗️ Arsitektur

```
lib/
├── main.dart                            # Entry point + _FirebaseStartup
├── app.dart                             # MaterialApp + MultiProvider
├── firebase_options.dart                # Konfigurasi FlutterFire (Android & Web)
├── core/
│   ├── constants/app_constants.dart     # Collection names, listing types, timeouts
│   ├── router/app_router.dart           # Centralized named routing
│   └── theme.dart                       # Material 3 AppTheme (Indigo/Teal + Amber)
├── features/
│   ├── auth/                            # AuthProvider + LoginScreen (Email & Demo)
│   ├── home/screens/                    # Feed GridView, search, kategori, badge notifikasi
│   ├── add_product/screens/             # Form tambah barang + kamera/galeri + kompresi
│   ├── item_detail/screens/             # Detail barang, info penjual, barter, chat, bookmark
│   ├── barter/screens/                  # Manajemen permintaan barter (Masuk/Terkirim)
│   ├── wishlist/screens/                # Tab Favorit & Pantau Kata Kunci (Notifikasi Cerdas)
│   ├── chat/screens/                    # Daftar chat & ruang obrolan real-time
│   ├── main_shell/screens/              # BottomNavigationBar shell
│   └── profile/screens/                 # Profil mahasiswa, edit profil, avatar, barang saya
├── services/
│   ├── firebase/                        # FirebaseAuthService
│   ├── firestore/                       # FirestoreItemService, Barter, Chat, User, Wishlist
│   ├── mock/                            # Implementasi mock untuk unit/widget testing
│   └── image_picker_service_impl.dart   # Pick + kompresi JPEG iteratif ≤ 300 KB
└── shared/
    ├── models/                          # Item, User, Barter, ChatRoom, ChatMessage, KeywordWatch
    └── widgets/                         # ItemCard, AppImage, SearchBarWidget, AuthGuardView, dll.
```

## 🛠️ Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.x (Dart 3.13) |
| Backend | Firebase (Authentication, Cloud Firestore; Storage opsional) |
| State Management | Provider (`MultiProvider`, `ChangeNotifier`) |
| Image Handling | `image_picker` + `flutter_image_compress` |
| UI & Fonts | Material 3 + `google_fonts` (Poppins & Inter) |

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK ≥ 3.13.0
- Firebase CLI (`firebase-tools`)
- Android Studio / LDPlayer / HP Android

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Konfigurasi Firebase
1. Pastikan `google-services.json` ada di `android/app/` dan `lib/firebase_options.dart` sesuai project Firebase.
2. Di [Firebase Console](https://console.firebase.google.com/):
   - Aktifkan **Authentication → Sign-in method → Email/Password**.
   - Aktifkan **Cloud Firestore** (buat database `(default)`).
   - *(Opsional)* Firebase Storage nonaktif secara default (`AppConstants.useFirebaseStorage = false`); gambar terkompresi disimpan sebagai base64 data URI di Firestore agar tetap gratis di **Spark Plan**.
3. Deploy rules pengembangan:
   ```bash
   firebase deploy --only firestore:rules
   ```
   *(Catatan: `firestore.rules` saat ini terbuka untuk demo/pengembangan agar Mode Demo berjalan tanpa Auth; perketat dengan `request.auth != null` sebelum rilis publik.)*

### 3. Jalankan & Uji Aplikasi
- **Testing (Unit & Widget):**
  ```bash
  flutter test
  ```
- **Debug di LDPlayer / HP Android:**
  ```bash
  adb connect 127.0.0.1:5555   # jika emulator belum terdeteksi otomatis
  flutter devices
  flutter run -d emulator-5554
  ```

## 🎓 Demo ke Dosen
Aplikasi ini memakai **Firebase sebagai backend cloud serverless**, jadi **tidak perlu menyewa/hosting server tambahan**:
1. Build APK rilis:
   ```bash
   flutter build apk --release
   ```
2. Bagikan file `build/app/outputs/flutter-apk/app-release.apk` (misalnya lewat Google Drive) untuk langsung dipasang di HP Android dosen atau dijalankan di LDPlayer.

## 📋 Firestore Collections

| Collection | Fields |
|------------|--------|
| `products` | `id, title, description, price, condition, category, listingType, imageUrl, sellerId, timestamp` |
| `categories` | `name` |
| `users` | `id, name, contact, email, studyProgram, photoUrl` |
| `barters` | `id, itemId, offerItemId, requesterId, ownerId, message, status, createdAt` |
| `chats` | `id, itemId, participants[], lastMessage, updatedAt` |
| `chats/{id}/messages` | `id, senderId, receiverId, text, timestamp` |
| `wishlists` | `itemIds[]` |
| `keyword_watches` | `id, userId, keyword, createdAt` |

## 👥 Tim Pengembang

| Nama | NIM / GitHub | Peran |
|------|--------------|-------|
| Dhafin Rifki Bayu Santoso | K3524025 (`Bayu274`) | Project Manager, Repository Lead & Auth |
| Faiz Rasyidan | K3522027 (`FaizRasyidan`) | UI Designer & Frontend Lead (Theme, Home & Search) |
| Abiyusafa Noer Rosyadi Agam | K3524085 (`Ayanora1`) | Camera, Image Compression & Add Product |
| Muhammad Irfan Maulana | K3524059 (`muhirfanmaulana1019`) | Detail Item & Wishlist |
| Fauzan Ahmad Ciptawan | K3523031 (`Famad-de`) | Real-time Chat & Navigation |

## 📄 License

This project is for educational purposes (Pemrograman Perangkat Bergerak — Semester 5).
