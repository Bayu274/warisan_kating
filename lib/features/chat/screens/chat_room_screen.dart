import 'package:flutter/material.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';
import 'package:provider/provider.dart';
import 'package:warisan_kating/features/auth/providers/auth_provider.dart';
import 'package:warisan_kating/services/chat_service.dart';
import 'package:warisan_kating/shared/models/chat_message_model.dart';

/// Real-time chat room with auto-scroll on new messages.
class ChatRoomScreen extends StatefulWidget {
  final String chatId;
  final String peerName;

  const ChatRoomScreen({
    super.key,
    required this.chatId,
    required this.peerName,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late final Stream<List<ChatMessage>> _messagesStream;

  static const List<String> _quickReplies = [
    'Barang masih ada?',
    'Bisa COD di kampus?',
    'Boleh nego?',
  ];

  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _messagesStream = context.read<ChatService>().messagesStream(widget.chatId);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String currentUserId) async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _sending = true);
    _msgCtrl.clear();

    try {
      final message = ChatMessage(
        id: '',
        senderId: currentUserId,
        receiverId: '',
        text: text,
        timestamp: DateTime.now(),
      );
      await context.read<ChatService>().sendMessage(widget.chatId, message);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim: $e')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthProvider>().currentUserId ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(widget.peerName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _messagesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Mulai percakapan atau pilih pesan cepat:'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: _quickReplies
                                .map(
                                  (reply) => ActionChip(
                                    label: Text(reply),
                                    onPressed: _sending
                                        ? null
                                        : () {
                                            _msgCtrl.text = reply;
                                            _send(currentUserId);
                                          },
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                _scrollToBottom();

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == currentUserId;
                    return _MessageBubble(message: msg, isMe: isMe);
                  },
                );
              },
            ),
          ),
          _InputBar(
            controller: _msgCtrl,
            sending: _sending,
            onSend: () => _send(currentUserId),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = isMe ? SketchPalette.sageLight : SketchPalette.paperLight;
    final seed = message.text.length * 7 + message.timestamp.minute;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: align,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            child: SketchBox(
              color: color,
              radius: 12,
              strokeWidth: 1.4,
              seed: seed,
              hatch: false,
              rotation: isMe ? 0.006 : -0.006,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(message.text, style: theme.textTheme.bodyMedium),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              _fmtTime(message.timestamp),
              style: theme.textTheme.labelSmall?.copyWith(
                color: SketchPalette.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmtTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                  hintText: 'Ketik pesan...',
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: sending ? null : onSend,
              child: SizedBox(
                width: 50,
                height: 50,
                child: SketchBox(
                  color: SketchPalette.sage,
                  radius: 26,
                  strokeWidth: 1.6,
                  seed: 61,
                  hatch: false,
                  padding: EdgeInsets.zero,
                  child: Center(
                    child: sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: SketchPalette.paperLight,
                            ),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            size: 22,
                            color: SketchPalette.paperLight,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
