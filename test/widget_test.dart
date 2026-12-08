import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:warisan_kating/app.dart';
import 'package:warisan_kating/services/mock/mock_auth_service.dart';
import 'package:warisan_kating/services/mock/mock_barter_service.dart';
import 'package:warisan_kating/services/mock/mock_chat_service.dart';
import 'package:warisan_kating/services/mock/mock_image_picker_service.dart';
import 'package:warisan_kating/services/mock/mock_item_service.dart';
import 'package:warisan_kating/services/mock/mock_user_service.dart';
import 'package:warisan_kating/services/mock/mock_wishlist_service.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestApp() {
    return WarisanKatingApp(
      authService: MockAuthService(),
      itemService: MockItemService(),
      barterService: MockBarterService(),
      chatService: MockChatService(),
      userService: MockUserService(),
      wishlistService: MockWishlistService(),
      imagePickerService: MockImagePickerService(),
    );
  }

  testWidgets('Home displays items and filters by search query', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Warisan Kating'), findsOneWidget);
    expect(find.text('Jaket Denim Vintage'), findsOneWidget);
    expect(find.text('Buku Kalkulus Edisi 10'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Kalkulus');
    await tester.pumpAndSettle();

    expect(find.text('Buku Kalkulus Edisi 10'), findsOneWidget);
    expect(find.text('Jaket Denim Vintage'), findsNothing);
  });

  testWidgets('Demo login unlocks Add Product validation and listing types', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Go to Tambah tab (auth-guarded when logged out)
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk untuk unggah barang'), findsOneWidget);

    // Sign in with Demo Mode
    await tester.ensureVisible(find.text('Coba Mode Demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba Mode Demo'));
    await tester.pumpAndSettle();

    // Form should now be visible
    expect(find.text('Jenis Penawaran'), findsOneWidget);
    expect(find.text('Harga (Rp)'), findsOneWidget);

    // Switching to Gratis hides price field
    await tester.tap(find.text('Gratis'));
    await tester.pumpAndSettle();
    expect(find.text('Harga (Rp)'), findsNothing);

    // Submitting empty form triggers validators
    await tester.ensureVisible(find.text('Simpan Barang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Barang'));
    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi'), findsOneWidget);
    expect(find.text('Kategori wajib diisi'), findsOneWidget);
  });
}
