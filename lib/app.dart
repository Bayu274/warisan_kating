import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/core/theme.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/auth_service.dart';
import 'package:warisan_kating/services/barter_service.dart';
import 'package:warisan_kating/services/chat_service.dart';
import 'package:warisan_kating/services/firebase/firebase_auth_service.dart';
import 'package:warisan_kating/services/firestore/firestore_barter_service.dart';
import 'package:warisan_kating/services/firestore/firestore_chat_service.dart';
import 'package:warisan_kating/services/firestore/firestore_item_service.dart';
import 'package:warisan_kating/services/firestore/firestore_user_service.dart';
import 'package:warisan_kating/services/firestore/firestore_wishlist_service.dart';
import 'package:warisan_kating/services/image_picker_service.dart';
import 'package:warisan_kating/services/image_picker_service_impl.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/services/wishlist_service.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';

class WarisanKatingApp extends StatelessWidget {
  final AuthService? authService;
  final ItemService? itemService;
  final BarterService? barterService;
  final ChatService? chatService;
  final UserService? userService;
  final WishlistService? wishlistService;
  final ImagePickerService? imagePickerService;

  const WarisanKatingApp({
    super.key,
    this.authService,
    this.itemService,
    this.barterService,
    this.chatService,
    this.userService,
    this.wishlistService,
    this.imagePickerService,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedAuth = authService ?? FirebaseAuthService();
    final resolvedUser = userService ?? FirestoreUserService();

    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: resolvedAuth),
        Provider<UserService>.value(value: resolvedUser),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService: resolvedAuth,
            userService: resolvedUser,
          ),
        ),
        Provider<ItemService>(
          create: (_) => itemService ?? FirestoreItemService(),
        ),
        Provider<BarterService>(
          create: (_) => barterService ?? FirestoreBarterService(),
        ),
        Provider<ChatService>(
          create: (_) => chatService ?? FirestoreChatService(),
        ),
        Provider<WishlistService>(
          create: (_) => wishlistService ?? FirestoreWishlistService(),
        ),
        Provider<ImagePickerService>(
          create: (_) => imagePickerService ?? ImagePickerServiceImpl(),
        ),
      ],
      child: MaterialApp(
        title: 'Warisan Kating',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) => SketchbookBackground(
          child: child ?? const SizedBox.shrink(),
        ),
        initialRoute: AppRouter.home,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
