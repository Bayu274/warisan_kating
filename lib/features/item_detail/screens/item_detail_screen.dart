import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/barter_service.dart';
import 'package:warisan_kating/services/chat_service.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/services/wishlist_service.dart';
import 'package:warisan_kating/shared/models/barter_model.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/models/user_model.dart';
import 'package:warisan_kating/shared/widgets/app_image.dart';

const _uuid = Uuid();

class ItemDetailScreen extends StatelessWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  String get _priceLabel {
    if (item.price <= 0) {
      return item.listingType == 'Jual' ? 'Barter / Gratis' : item.listingType;
    }
    return 'Rp ${item.price.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUserId = context.watch<AuthProvider>().currentUserId;
    final isOwner = currentUserId != null && currentUserId == item.sellerId;
    final wishlistService = context.read<WishlistService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          if (currentUserId == null)
            IconButton(
              tooltip: 'Simpan ke Wishlist',
              onPressed: () => Navigator.pushNamed(context, AppRouter.login),
              icon: const Icon(Icons.bookmark_border_rounded),
            )
          else
            StreamBuilder<Set<String>>(
              stream: wishlistService.bookmarkedIdsStream(currentUserId),
              builder: (context, snap) {
                final saved = (snap.data ?? const <String>{}).contains(item.id);
                return IconButton(
                  tooltip: saved ? 'Hapus dari Wishlist' : 'Simpan ke Wishlist',
                  onPressed: () =>
                      wishlistService.toggleBookmark(currentUserId, item.id),
                  icon: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: saved ? theme.colorScheme.primary : null,
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 24, 4),
              child: SketchBox(
                color: SketchPalette.paperLight,
                radius: 8,
                strokeWidth: 1.8,
                seed: item.id.hashCode & 0xFFFF,
                rotation: -0.012,
                tape: SketchPalette.tapeYellow,
                padding: const EdgeInsets.fromLTRB(9, 12, 9, 9),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: SketchBox(
                    color: SketchPalette.paperShade,
                    radius: 5,
                    strokeWidth: 1.2,
                    shadow: false,
                    seed: 8,
                    padding: const EdgeInsets.all(3),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: AppImage(
                        url: item.imageUrl,
                        placeholder: _placeholder(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    _priceLabel,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.sell_outlined, size: 16),
                        label: Text(item.listingType),
                      ),
                      if (item.category.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.folder_outlined, size: 16),
                          label: Text(item.category),
                        ),
                      Chip(
                        avatar: const Icon(Icons.verified_outlined, size: 16),
                        label: Text(item.condition),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<User?>(
                    future: context.read<UserService>().getUserById(
                      item.sellerId,
                    ),
                    builder: (context, snap) {
                      final seller = snap.data;
                      final label = seller == null
                          ? 'Penjual: ${item.sellerId}'
                          : seller.studyProgram.isNotEmpty
                          ? 'Penjual: ${seller.name} (${seller.studyProgram})'
                          : 'Penjual: ${seller.name}';
                      return _infoChip(Icons.person_outline, label);
                    },
                  ),
                  const SizedBox(height: 6),
                  _infoChip(Icons.access_time, _fmtDate(item.timestamp)),
                  const SizedBox(height: 16),
                  const SketchDivider(),
                  const SizedBox(height: 8),
                  Text('Deskripsi', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(item.description, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: isOwner
              ? FilledButton.icon(
                  onPressed: () => _confirmDelete(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus Barang Saya'),
                )
              : Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          if (currentUserId == null) {
                            Navigator.pushNamed(context, AppRouter.login);
                            return;
                          }
                          _showBarterDialog(context, currentUserId);
                        },
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text('Ajukan Barter'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (currentUserId == null) {
                            Navigator.pushNamed(context, AppRouter.login);
                            return;
                          }
                          _openChat(context, currentUserId);
                        },
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text('Hubungi'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: Text('Barang "${item.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await context.read<ItemService>().deleteItem(item.id);
      if (!context.mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Barang berhasil dihapus.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  Future<void> _openChat(BuildContext context, String currentUserId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final userService = context.read<UserService>();
      final room = await context.read<ChatService>().getOrCreateRoom(
            userId: currentUserId,
            peerId: item.sellerId,
            itemId: item.id,
          );
      User? peer;
      try {
        peer = await userService.getUserById(item.sellerId);
      } catch (_) {}

      if (!context.mounted) return;
      Navigator.pop(context);
      Navigator.pushNamed(context, AppRouter.chatRoom, arguments: {
        'chatId': room.id,
        'peerName': peer?.name ?? item.sellerId,
      });
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal membuka chat: $e')));
    }
  }

  void _showBarterDialog(BuildContext context, String currentUserId) {
    showDialog(
      context: context,
      builder: (_) => _BarterDialog(item: item, currentUserId: currentUserId),
    );
  }

  Widget _placeholder() =>
      Center(child: Icon(Icons.image_outlined, size: 64, color: SketchPalette.inkSoft));

  Widget _infoChip(IconData icon, String label) => Row(
        children: [
          Icon(icon, size: 18, color: SketchPalette.inkSoft),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label, style: TextStyle(color: SketchPalette.ink)),
          ),
        ],
      );

  String _fmtDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';
}

class _BarterDialog extends StatefulWidget {
  final Item item;
  final String currentUserId;

  const _BarterDialog({required this.item, required this.currentUserId});

  @override
  State<_BarterDialog> createState() => _BarterDialogState();
}

class _BarterDialogState extends State<_BarterDialog> {
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ajukan Barter'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Kamu ingin barter untuk "${widget.item.title}"'),
          const SizedBox(height: 12),
          TextField(
            controller: _msgCtrl,
            decoration: const InputDecoration(
              labelText: 'Pesan / tawarkan barang',
            ),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () async {
            final text = _msgCtrl.text.trim();
            if (text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tulis tawaran bartermu dulu.')),
              );
              return;
            }
            final barter = Barter(
              id: _uuid.v4(),
              itemId: widget.item.id,
              offerItemId: '',
              requesterId: widget.currentUserId,
              ownerId: widget.item.sellerId,
              message: text,
              status: BarterStatus.pending,
              createdAt: DateTime.now(),
            );
            final barterService = context.read<BarterService>();
            final navigator = Navigator.of(context);
            final messenger = ScaffoldMessenger.of(context);
            try {
              await barterService.createRequest(barter);
              if (!mounted) return;
              navigator.pop();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Permintaan barter terkirim!'),
                ),
              );
            } catch (e) {
              if (!mounted) return;
              navigator.pop();
              messenger.showSnackBar(
                SnackBar(content: Text('Gagal mengirim: $e')),
              );
            }
          },
          child: const Text('Kirim'),
        ),
      ],
    );
  }
}
