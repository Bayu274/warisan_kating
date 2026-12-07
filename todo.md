# Warisan Kating — Sprint Checklist

## ~~Sprint 1: Project Setup & Core Architecture~~ ✅
- [x] Initialize Flutter project
- [x] Create scalable folder structure (`lib/features`, `lib/core`, `lib/shared`, `lib/services`)
- [x] Add essential dependencies (Firebase, Provider, image_picker, flutter_image_compress, uuid, google_fonts)
- [x] Setup routing & BottomNavigationBar shell (Home, Add, Chat, Profile)
- [x] Create data models — `Item`, `User`, `ChatMessage`, `ChatRoom`, `Barter`, `KeywordWatch`
- [x] Create abstract service layer + mock implementations for offline UI testing
- [x] `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in `main.dart`
- [x] Global `AppTheme` design system (Indigo/Teal + Amber palette, Poppins/Inter typography, 12px shapes)

## ~~Sprint 2: Authentication & User Profile~~ ✅
- [x] Firebase Auth — email/password sign-up & login (`FirebaseAuthService`) + Mode Demo
- [x] Auth state management with `AuthProvider` (Provider)
- [x] User profile CRUD (Firestore `users` collection via `FirestoreUserService`)
- [x] Profile edit dialog & avatar upload (compressed with `image_picker` + base64/Storage)
- [x] Auth guard (`AuthGuardView`) on protected tabs & actions (Add, Chat, Barter, Wishlist)

## ~~Sprint 3: Product Listings & Barter Flow~~ ✅
- [x] Product model & Firestore `products` + `categories` collections
- [x] Home feed — real-time `StreamBuilder` from Firestore `products` + category chips & search bar
- [x] Wire live Firebase services via `MultiProvider` into `WarisanKatingApp`
- [x] Add-product form (title, desc, dynamic category, price, condition dropdown)
- [x] Image picker integration (camera + gallery via bottom sheet)
- [x] Image compression — iterative JPEG quality reduction to ≤ 300 KB
- [x] `FirestoreItemService` — save item & compressed image cleanly with error handling
- [x] Error handling (try-catch & timeouts on all Firestore/Auth operations)
- [x] Product detail screen (hero image, seller info lookup, description, delete own item)
- [x] Barter request flow (create via dialog, accept, reject, complete)
- [x] Barter model + `FirestoreBarterService` (Firestore `barters` collection)

## ~~Sprint 4: Chat, Notifications & Polish~~ ✅
- [x] Real-time chat per item (Firestore sub-collection `chats/{chatId}/messages`)
- [x] Chat list screen with resolved peer display names
- [x] Chat room screen (message bubbles, auto-scroll, cached stream, send bar)
- [x] "Hubungi" on item detail → `getOrCreateRoom` → chat room
- [x] Reusable `EmptyStateWidget`, `ErrorStateWidget`, and `AppImage`
- [x] Loading indicators on image loads, chat room creation, data streams
- [x] Empty & error states across Home, Chat, Barter, Wishlist, and Profile
- [x] Comprehensive `README.md` & `todo.md` cleanup

## ~~Fitur Tambahan & QA~~ ✅
- [x] Wishlist / bookmark barang favorit (`WishlistScreen` & `ItemCard` toggle)
- [x] Keyword watch & notifikasi cerdas in-app (badge & list barang cocok)
- [x] Jenis penawaran (`Jual`, `Barter`, `Gratis`, `Pinjam`) + indikator waktu upload di kartu
- [x] Halaman manajemen permintaan barter (`BarterRequestsScreen`: Masuk/Terkirim, Terima/Tolak/Selesai)
- [x] Network timeouts + Spark-plan image storage (base64 in Firestore, tanpa wajib paket Blaze)
- [x] `firestore.rules` & `storage.rules` + deploy rules ke project `warisan-kating`
- [x] Unit & widget tests (`flutter test` — 9 passed, `flutter analyze` — 0 issues)
- [x] Verifikasi debug & release build di LDPlayer (`emulator-5554`, Android 14)
- [x] Release APK (`build/app/outputs/flutter-apk/app-release.apk`)

---
> **Current status:** 🚀 v1.0.0 release — Seluruh Sprint 1–4, fitur tambahan, pengujian, dan build APK rilis selesai.
