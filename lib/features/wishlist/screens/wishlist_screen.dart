import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/services/wishlist_service.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/models/wishlist_watch_model.dart';
import 'package:warisan_kating/shared/widgets/auth_guard_view.dart';
import 'package:warisan_kating/shared/widgets/empty_state_widget.dart';
import 'package:warisan_kating/shared/widgets/item_card.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final _keywordCtrl = TextEditingController();
  late final WishlistService _wishlistService;
  late final ItemService _itemService;
  late final Stream<List<Item>> _itemsStream;
  bool _streamsReady = false;
  String? _streamUserId;
  late Stream<Set<String>> _bookmarkStream;
  late Stream<List<KeywordWatch>> _watchStream;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _wishlistService = context.read<WishlistService>();
    _itemService = context.read<ItemService>();
    _itemsStream = _itemService.itemsStream();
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
    _keywordCtrl.dispose();
    super.dispose();
  }

  Future<void> _addKeyword(String userId) async {
    final kw = _keywordCtrl.text.trim();
    if (kw.isEmpty) return;

    setState(() => _adding = true);
    try {
      await context.read<WishlistService>().addWatch(userId, kw);
      _keywordCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambah kata kunci: $e')),
      );
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUserId;
    _syncUserStreams(userId);
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Wishlist & Pantauan')),
        body: const AuthGuardView(
          title: 'Masuk untuk simpan wishlist',
          subtitle:
              'Simpan barang favorit dan pantau kata kunci barang yang kamu cari.',
          icon: Icons.bookmark_outline_rounded,
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wishlist & Notifikasi'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Favorit'),
              Tab(text: 'Pantau Kata Kunci'),
            ],
          ),
        ),
        body: StreamBuilder<List<Item>>(
          stream: _itemsStream,
          builder: (context, itemsSnap) {
            final allItems = itemsSnap.data ?? const <Item>[];

            return TabBarView(
              children: [
                // Tab 1: Bookmarked items
                StreamBuilder<Set<String>>(
                  stream: _bookmarkStream,
                  builder: (context, idsSnap) {
                    if (idsSnap.connectionState == ConnectionState.waiting &&
                        itemsSnap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final ids = idsSnap.data ?? const <String>{};
                    final saved =
                        allItems.where((item) => ids.contains(item.id)).toList();

                    if (saved.isEmpty) {
                      return const EmptyStateWidget(
                        icon: Icons.bookmark_border_rounded,
                        title: 'Wishlist masih kosong',
                        subtitle:
                            'Tekan ikon simpan pada barang yang kamu suka agar mudah ditemukan.',
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.64,
                      ),
                      itemCount: saved.length,
                      itemBuilder: (context, index) {
                        final item = saved[index];
                        return ItemCard(
                          item: item,
                          isBookmarked: true,
                          onBookmarkTap: () =>
                              _wishlistService.toggleBookmark(userId, item.id),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRouter.itemDetail,
                            arguments: item,
                          ),
                        );
                      },
                    );
                  },
                ),

                // Tab 2: Smart Keyword Watches & Matching Notifications
                StreamBuilder<List<KeywordWatch>>(
                  stream: _watchStream,
                  builder: (context, watchSnap) {
                    final watches = watchSnap.data ?? const <KeywordWatch>[];
                    final matched = allItems
                        .where(
                          (item) => watches.any((w) => w.matchesItem(item)),
                        )
                        .toList();

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          'Pantau Barang Dicari',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Simpan kata kunci (misal: "Jas Lab" atau "Kalkulus") untuk melihat notifikasi barang yang cocok.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _keywordCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'Contoh: Jas Lab Ukuran L',
                                ),
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _addKeyword(userId),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed:
                                  _adding ? null : () => _addKeyword(userId),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(84, 48),
                              ),
                              child: const Text('Simpan'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (watches.isNotEmpty) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: watches
                                .map(
                                  (w) => InputChip(
                                    label: Text(w.keyword),
                                    onDeleted: () =>
                                        _wishlistService.removeWatch(w.id),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Text(
                          'Notifikasi Cerdas (${matched.length} cocok)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        if (watches.isEmpty)
                          const EmptyStateWidget(
                            icon: Icons.notifications_none_rounded,
                            title: 'Belum ada kata kunci',
                            subtitle:
                                'Tambahkan kata kunci di atas untuk mendapatkan info barang yang sesuai.',
                          )
                        else if (matched.isEmpty)
                          const EmptyStateWidget(
                            icon: Icons.search_rounded,
                            title: 'Belum ada barang yang cocok',
                            subtitle:
                                'Barang baru yang sesuai kata kuncimu akan muncul otomatis di sini.',
                          )
                        else
                          ...matched.map(
                            (item) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: Icon(
                                  Icons.notifications_active_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                title: Text(item.title),
                                subtitle: Text(
                                  '${item.listingType} • ${item.category.isEmpty ? item.condition : item.category}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRouter.itemDetail,
                                  arguments: item,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
