/// Core constants — collection names, default categories, and listing types.
class AppConstants {
  AppConstants._();

  static const String appName = 'Warisan Kating';

  /// Firebase Storage requires the Blaze plan for new projects.
  /// false = store compressed images (<=300 KB) as base64 data URIs in Firestore.
  static const bool useFirebaseStorage = false;
  static const Duration networkTimeout = Duration(seconds: 30);

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String bartersCollection = 'barters';
  static const String chatsCollection = 'chats';
  static const String wishlistsCollection = 'wishlists';
  static const String watchesCollection = 'keyword_watches';

  static const List<String> defaultCategories = [
    'Buku',
    'Elektronik',
    'Perabotan',
    'Pakaian',
    'Sepatu',
    'Aksesoris',
  ];

  static const List<String> listingTypes = [
    'Jual',
    'Barter',
    'Gratis',
    'Pinjam',
  ];
}
