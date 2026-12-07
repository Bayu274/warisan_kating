import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/core/router/app_router.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/chat_service.dart';
import 'package:warisan_kating/services/user_service.dart';
import 'package:warisan_kating/shared/models/chat_room_model.dart';
import 'package:warisan_kating/shared/models/user_model.dart';
import 'package:warisan_kating/shared/widgets/auth_guard_view.dart';
import 'package:warisan_kating/shared/widgets/empty_state_widget.dart';
import 'package:warisan_kating/shared/widgets/error_state_widget.dart';

/// Lists all chat rooms for the current user.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUserId;

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: userId == null
          ? const AuthGuardView(
              title: 'Masuk untuk mulai chat',
              subtitle:
                  'Negosiasi harga, barter, dan janji COD kampus secara langsung.',
              icon: Icons.chat_bubble_outline_rounded,
            )
          : StreamBuilder<List<ChatRoom>>(
              stream: context.read<ChatService>().roomsStream(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return ErrorStateWidget(
                    message: 'Gagal memuat percakapan.\n${snapshot.error}',
                  );
                }

                final rooms = snapshot.data ?? [];

                if (rooms.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.chat_outlined,
                    title: 'Belum ada percakapan',
                    subtitle:
                        'Mulai chat dengan menekan tombol "Hubungi" di halaman produk.',
                  );
                }

                return ListView.separated(
                  itemCount: rooms.length,
                  separatorBuilder: (_, _) => const SketchDivider(height: 10, indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    final peerId = room.participants.firstWhere(
                      (p) => p != userId,
                      orElse: () => 'Mahasiswa',
                    );

                    return FutureBuilder<User?>(
                      future: context.read<UserService>().getUserById(peerId),
                      builder: (context, userSnap) {
                        final peerName = userSnap.data?.name ?? peerId;
                        final initial = peerName.isNotEmpty
                            ? peerName[0].toUpperCase()
                            : 'M';

                        return ListTile(
                          leading: SizedBox(
                            width: 44,
                            height: 44,
                            child: SketchBox(
                              color: SketchPalette.sageLight,
                              radius: 24,
                              strokeWidth: 1.4,
                              seed: initial.codeUnitAt(0),
                              hatch: false,
                              padding: EdgeInsets.zero,
                              child: Center(
                                child: Text(
                                  initial,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                            ),
                          ),
                          title: Text(peerName),
                          subtitle: Text(
                            room.lastMessage.isEmpty
                                ? 'Belum ada pesan'
                                : room.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            _formatTime(room.updatedAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRouter.chatRoom,
                            arguments: {
                              'chatId': room.id,
                              'peerName': peerName,
                            },
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
