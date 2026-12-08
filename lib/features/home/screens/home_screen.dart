import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/core/constants/app_constants.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/services/wishlist_service.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/models/wishlist_watch_model.dart';
import 'package:warisan_kating/shared/widgets/empty_state_widget.dart';
import 'package:warisan_kating/shared/widgets/error_state_widget.dart';
import 'package:warisan_kating/shared/widgets/item_card.dart';
import 'package:warisan_kating/shared/widgets/search_bar_widget.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  late final ItemService _itemService;
  late final WishlistService _wishlistService;
  late final Stream<List<Item>> _itemsStream;
  late final Stream<List<String>> _categoriesStream;
  bool _streamsReady = false;
  String? _streamUserId;
  late Stream<Set<String>> _bookmarkStream;
  late Stream<List<KeywordWatch>> _watchStream;
  String _query = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _itemService = context.read<ItemService>();
    _wishlistService = context.read<WishlistService>();
    _itemsStream = _itemService.itemsStream();
    _categoriesStream = _itemService.categoriesStream();
  }

  void _syncUserStreams(String? userId) {
    if (_streamsReady && userId == _streamUserId) return;
    _streamsReady = true;
    _streamUserId = userId;
    if (userId == null) {
      _bookmarkStream = Stream.value(const <String>{});
      _watchStream = Stream.value(const <KeywordWatch>[]);
    } else {
      _bookmarkStream = _wishlistService.bookmarkedIdsStream(userId);
      _watchStream = _wishlistService.watchesStream(userId);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Item> _filterItems(List<Item> items) {
    final query = _query.trim().toLowerCase();
    return items.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == null ||
          item.category.toLowerCase() == _selectedCategory!.toLowerCase();
      return matchesQuery && matchesCategory;
    }).toList();
  }

  void _handleBookmarkTap(String? userId, String itemId) {
    if (userId == null) {
      Navigator.pushNamed(context, AppRouter.login);
      return;
    }
    _wishlistService.toggleBookmark(userId, itemId).catchError((Object e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui wishlist: $e')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final userId = auth.currentUserId;
    _syncUserStreams(userId);

    return StreamBuilder<List<Item>>(
      stream: _itemsStream,
      builder: (context, itemsSnapshot) {
        final allItems = itemsSnapshot.data ?? const <Item>[];

        return StreamBuilder<Set<String>>(
          stream: _bookmarkStream,
          builder: (context, bookmarkSnapshot) {
            final bookmarkedIds = bookmarkSnapshot.data ?? const <String>{};

            return StreamBuilder<List<KeywordWatch>>(
              stream: _watchStream,
              builder: (context, watchesSnapshot) {
                final watches = watchesSnapshot.data ?? const <KeywordWatch>[];
                final watchMatches = allItems
                    .where((item) => watches.any((w) => w.matchesItem(item)))
                    .length;

                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Warisan Kating'),
                    centerTitle: false,
                    actions: [
                      IconButton(
                        tooltip: 'Wishlist & Notifikasi',
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRouter.wishlist),
                        icon: Badge(
                          isLabelVisible: watchMatches > 0,
                          label: Text('$watchMatches'),
                          child: const Icon(Icons.bookmarks_outlined),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: IconButton(
                          tooltip: userId == null ? 'Masuk' : 'Barter',
                          onPressed: () => Navigator.pushNamed(
                            context,
                            userId == null
                                ? AppRouter.login
                                : AppRouter.barterRequests,
                          ),
                          icon: SizedBox(
                            width: 38,
                            height: 38,
                            child: SketchBox(
                              color: SketchPalette.sageLight,
                              borderColor: SketchPalette.ink,
                              radius: 20,
                              strokeWidth: 1.4,
                              seed: 41,
                              hatch: false,
                              padding: EdgeInsets.zero,
                              child: Center(
                                child: Icon(
                                  userId == null
                                      ? Icons.person_outline_rounded
                                      : Icons.swap_horiz_rounded,
                                  size: 20,
                                  color: SketchPalette.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  body: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                          child: SearchBarWidget(
                            controller: _searchController,
                            onChanged: (value) => setState(() => _query = value),
                          ),
                        ),
                        SizedBox(
                          height: 52,
                          child: StreamBuilder<List<String>>(
                            stream: _categoriesStream,
                            builder: (context, categorySnapshot) {
                              final categories = <String>{
                                ...AppConstants.defaultCategories,
                                ...?categorySnapshot.data,
                              }.toList()
                                ..sort(
                                  (a, b) => a.toLowerCase().compareTo(
                                    b.toLowerCase(),
                                  ),
                                );
                              if (_selectedCategory != null &&
                                  !categories.any(
                                    (category) =>
                                        category.toLowerCase() ==
                                        _selectedCategory!.toLowerCase(),
                                  )) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (mounted) {
                                    setState(() => _selectedCategory = null);
                                  }
                                });
                              }
                              return ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                                scrollDirection: Axis.horizontal,
                                itemCount: categories.length + 1,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final category = index == 0
                                      ? null
                                      : categories[index - 1];
                                  final selected = category == _selectedCategory;
                                  return ChoiceChip(
                                    label: Text(category ?? 'Semua'),
                                    selected: selected,
                                    showCheckmark: false,
                                    onSelected: (_) => setState(
                                      () => _selectedCategory = category,
                                    ),
                                    labelStyle: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: selected
                                              ? SketchPalette.paperLight
                                              : SketchPalette.ink,
                                        ),
                                    selectedColor: colors.primary,
                                    backgroundColor: SketchPalette.paperLight,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: SketchHeading(
                                    _selectedCategory == null
                                        ? 'Barang pilihan'
                                        : _selectedCategory!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                ),
                              ),
                              if (_query.isNotEmpty || _selectedCategory != null)
                                Text(
                                  '${_filterItems(allItems).length} barang',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.onSurfaceVariant),
                                )
                              else if (allItems.isNotEmpty)
                                Text(
                                  '${allItems.length} barang',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              if (itemsSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(),
                                      SizedBox(height: 12),
                                      Text('Memuat barang...'),
                                    ],
                                  ),
                                );
                              }
                              if (itemsSnapshot.hasError) {
                                return ErrorStateWidget(
                                  message:
                                      'Barang gagal dimuat. Periksa koneksi lalu coba lagi.\n${itemsSnapshot.error}',
                                );
                              }

                              if (allItems.isEmpty) {
                                return const EmptyStateWidget(
                                  icon: Icons.storefront_outlined,
                                  title: 'Belum ada barang',
                                  subtitle:
                                      'Barang yang diunggah mahasiswa akan muncul di sini.',
                                );
                              }

                              final items = _filterItems(allItems);
                              if (items.isEmpty) {
                                return EmptyStateWidget(
                                  icon: Icons.search_off_rounded,
                                  title: 'Barang tidak ditemukan',
                                  subtitle:
                                      'Coba kata kunci atau kategori lain.',
                                  actionLabel: 'Reset Filter',
                                  onAction: () {
                                    _searchController.clear();
                                    setState(() {
                                      _query = '';
                                      _selectedCategory = null;
                                    });
                                  },
                                );
                              }

                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  final width = constraints.maxWidth;
                                  final columns = width >= 900
                                      ? 4
                                      : width >= 600
                                      ? 3
                                      : 2;
                                  return GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      18,
                                      10,
                                      20,
                                      28,
                                    ),
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior.onDrag,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: columns,
                                          mainAxisSpacing: 18,
                                          crossAxisSpacing: 16,
                                          childAspectRatio:
                                              width < 360 ? 0.60 : 0.64,
                                        ),
                                    itemCount: items.length,
                                    itemBuilder: (context, index) {
                                      final item = items[index];
                                      return ItemCard(
                                        item: item,
                                        isBookmarked:
                                            bookmarkedIds.contains(item.id),
                                        onBookmarkTap: () =>
                                            _handleBookmarkTap(userId, item.id),
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          AppRouter.itemDetail,
                                          arguments: item,
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
