import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/barter_service.dart';
import 'package:warisan_kating/services/item_service.dart';
import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/shared/models/barter_model.dart';
import 'package:warisan_kating/shared/models/item_model.dart';
import 'package:warisan_kating/shared/widgets/auth_guard_view.dart';
import 'package:warisan_kating/shared/widgets/empty_state_widget.dart';
import 'package:warisan_kating/shared/widgets/error_state_widget.dart';

class BarterRequestsScreen extends StatelessWidget {
  const BarterRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUserId;
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Permintaan Barter')),
        body: const AuthGuardView(
          title: 'Masuk untuk kelola barter',
          subtitle: 'Lihat tawaran barter masuk dan keluar setelah login.',
          icon: Icons.swap_horiz_rounded,
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Permintaan Barter'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Masuk'),
              Tab(text: 'Terkirim'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BarterList(
              stream: context.read<BarterService>().incomingRequests(userId),
              isIncoming: true,
            ),
            _BarterList(
              stream: context.read<BarterService>().outgoingRequests(userId),
              isIncoming: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _BarterList extends StatelessWidget {
  final Stream<List<Barter>> stream;
  final bool isIncoming;

  const _BarterList({required this.stream, required this.isIncoming});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Barter>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorStateWidget(
            message: 'Gagal memuat data barter.\n${snapshot.error}',
          );
        }

        final list = snapshot.data ?? const <Barter>[];
        if (list.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.swap_horiz_rounded,
            title: isIncoming
                ? 'Belum ada tawaran masuk'
                : 'Belum ada pengajuan barter',
            subtitle: isIncoming
                ? 'Tawaran barter untuk barangmu akan tampil di sini.'
                : 'Ajukan barter dari halaman detail barang.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _BarterTile(
            barter: list[index],
            isIncoming: isIncoming,
          ),
        );
      },
    );
  }
}

class _BarterTile extends StatelessWidget {
  final Barter barter;
  final bool isIncoming;

  const _BarterTile({required this.barter, required this.isIncoming});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final barterService = context.read<BarterService>();
    final peerId = isIncoming ? barter.requesterId : barter.ownerId;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: FutureBuilder<Item?>(
                    future: context.read<ItemService>().getItemById(barter.itemId),
                    builder: (context, snap) => Text(
                      snap.data?.title ?? 'Barang #${barter.itemId}',
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(status: barter.status),
              ],
            ),
            const SizedBox(height: 6),
            FutureBuilder(
              future: context.read<UserService>().getUserById(peerId),
              builder: (context, snap) {
                final peerName = snap.data?.name ?? peerId;
                return Text(
                  isIncoming ? 'Dari: $peerName' : 'Pemilik: $peerName',
                  style: theme.textTheme.bodySmall,
                );
              },
            ),
            if (barter.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '"${barter.message}"',
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (isIncoming && barter.status == BarterStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _runAction(
                        context,
                        () => barterService.rejectRequest(barter.id),
                        'Permintaan barter ditolak.',
                      ),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _runAction(
                        context,
                        () => barterService.acceptRequest(barter.id),
                        'Permintaan barter diterima!',
                      ),
                      child: const Text('Terima'),
                    ),
                  ),
                ],
              ),
            ] else if (barter.status == BarterStatus.accepted) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _runAction(
                  context,
                  () => barterService.completeRequest(barter.id),
                  'Barter ditandai selesai!',
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Tandai Selesai'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _runAction(
    BuildContext context,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status: $e')),
      );
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final BarterStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      BarterStatus.pending => ('Menunggu', Colors.orange),
      BarterStatus.accepted => ('Diterima', Colors.green),
      BarterStatus.rejected => ('Ditolak', Colors.red),
      BarterStatus.completed => ('Selesai', Colors.indigo),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
