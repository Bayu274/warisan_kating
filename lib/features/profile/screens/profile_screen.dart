import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/image_picker_service.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/models/user_model.dart';
import 'package:warisan_kating/shared/widgets/app_image.dart';
import 'package:warisan_kating/shared/widgets/auth_guard_view.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Keluar',
              onPressed: () => auth.signOut(),
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: user == null
          ? const AuthGuardView(
              title: 'Belum masuk',
              subtitle:
                  'Login atau buat akun untuk mengelola profil, barang unggahan, barter, dan wishlist.',
              icon: Icons.person_outline_rounded,
            )
          : _SignedInProfileBody(user: user, isDemo: auth.isDemo),
    );
  }
}

class _SignedInProfileBody extends StatelessWidget {
  final User user;
  final bool isDemo;

  const _SignedInProfileBody({required this.user, required this.isDemo});

  Future<void> _changeAvatar(BuildContext context) async {
    final picker = context.read<ImagePickerService>();
    final file = await picker.pickFromGallery();
    if (file == null || !context.mounted) return;

    try {
      await context.read<AuthProvider>().updateAvatar(file);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui foto: $e')),
      );
    }
  }

  void _showEditDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: user.name);
    final prodiCtrl = TextEditingController(text: user.studyProgram);
    final contactCtrl = TextEditingController(text: user.contact);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: prodiCtrl,
                decoration: const InputDecoration(labelText: 'Program Studi'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contactCtrl,
                decoration: const InputDecoration(labelText: 'Kontak / No. HP'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              try {
                await context.read<AuthProvider>().updateProfile(
                      name: nameCtrl.text,
                      studyProgram: prodiCtrl.text,
                      contact: contactCtrl.text,
                    );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              } catch (e) {
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan: $e')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      prodiCtrl.dispose();
      contactCtrl.dispose();
    });
  }

  Future<void> _deleteItem(BuildContext context, Item item) async {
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

    try {
      await context.read<ItemService>().deleteItem(item.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barang berhasil dihapus.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final itemService = context.read<ItemService>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Stack(
                  children: [
                    SketchBox(
                      color: SketchPalette.paperLight,
                      radius: 40,
                      strokeWidth: 1.7,
                      seed: 71,
                      hatch: false,
                      padding: const EdgeInsets.all(4),
                      child: CircleAvatar(
                        radius: 31,
                        backgroundColor: colors.primaryContainer,
                        backgroundImage: user.photoUrl.isNotEmpty
                            ? appImageProvider(user.photoUrl)
                            : null,
                        child: user.photoUrl.isEmpty
                            ? Text(
                                user.name.isNotEmpty
                                    ? user.name[0].toUpperCase()
                                    : 'M',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: colors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: () => _changeAvatar(context),
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: SketchBox(
                            color: SketchPalette.sage,
                            radius: 16,
                            strokeWidth: 1.3,
                            seed: 72,
                            hatch: false,
                            padding: EdgeInsets.zero,
                            child: const Center(
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: SketchPalette.paperLight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              style: theme.textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDemo) ...[
                            const SizedBox(width: 6),
                            const SketchSticker(label: 'Demo'),
                          ],
                        ],
                      ),
                      if (user.studyProgram.isNotEmpty)
                        Text(
                          user.studyProgram,
                          style: theme.textTheme.bodySmall,
                        ),
                      if (user.email.isNotEmpty)
                        Text(user.email, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Profil',
                  onPressed: () => _showEditDialog(context),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.swap_horiz_rounded, color: colors.primary),
                title: const Text('Permintaan Barter'),
                subtitle: const Text('Kelola tawaran masuk & terkirim'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.pushNamed(context, AppRouter.barterRequests),
              ),
              const SketchDivider(height: 8, indent: 14, endIndent: 14),
              ListTile(
                leading: Icon(Icons.bookmark_outline, color: colors.primary),
                title: const Text('Wishlist & Pantau Kata Kunci'),
                subtitle: const Text('Barang favorit dan notifikasi cerdas'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRouter.wishlist),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: SketchHeading(
            'Barang Saya',
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 10),
        StreamBuilder<List<Item>>(
          stream: itemService.itemsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final myItems = (snapshot.data ?? const <Item>[])
                .where((item) => item.sellerId == user.id)
                .toList();

            if (myItems.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Kamu belum mengunggah barang. Gunakan tab Add untuk mulai berbagi!',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return Column(
              children: myItems
                  .map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 16, right: 4),
                      child: ListTile(
                        leading: SketchBox(
                          color: SketchPalette.paperShade,
                          radius: 6,
                          strokeWidth: 1.2,
                          shadow: false,
                          seed: item.id.hashCode & 0xFFFF,
                          padding: const EdgeInsets.all(2),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: SizedBox.square(
                              dimension: 44,
                              child: AppImage(
                                url: item.imageUrl,
                                placeholder: const Icon(Icons.image_outlined),
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          item.price <= 0
                              ? item.listingType
                              : 'Rp ${item.price.toStringAsFixed(0)}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Hapus',
                          onPressed: () => _deleteItem(context, item),
                          icon: Icon(
                            Icons.delete_outline,
                            color: colors.error,
                          ),
                        ),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRouter.itemDetail,
                          arguments: item,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
