import 'package:flutter/material.dart';
import 'package:warisan_kating/features/auth/screens/login_screen.dart';
import 'package:warisan_kating/features/barter/screens/barter_requests_screen.dart';
import 'package:warisan_kating/features/chat/screens/chat_room_screen.dart';
import 'package:warisan_kating/features/item_detail/screens/item_detail_screen.dart';
import 'package:warisan_kating/features/main_shell/screens/main_shell_screen.dart';
import 'package:warisan_kating/features/wishlist/screens/wishlist_screen.dart';
import 'package:warisan_kating/shared/models/item_model.dart';

/// Centralized named-route definitions.
class AppRouter {
  AppRouter._();

  static const String home = '/';
  static const String login = '/login';
  static const String addProduct = '/add-product';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String itemDetail = '/item-detail';
  static const String chatRoom = '/chat-room';
  static const String barterRequests = '/barter-requests';
  static const String wishlist = '/wishlist';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const MainShellScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case itemDetail:
        final item = settings.arguments as Item;
        return MaterialPageRoute(
          builder: (_) => ItemDetailScreen(item: item),
        );

      case chatRoom:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ChatRoomScreen(
            chatId: args['chatId'] as String,
            peerName: args['peerName'] as String,
          ),
        );

      case barterRequests:
        return MaterialPageRoute(builder: (_) => const BarterRequestsScreen());

      case wishlist:
        return MaterialPageRoute(builder: (_) => const WishlistScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('404 — Halaman tidak ditemukan')),
          ),
        );
    }
  }
}
