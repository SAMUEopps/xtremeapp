/*import 'package:flutter/material.dart';
import '../../services/chat_service.dart';
import '../../models/chat_models.dart';
import 'chat_detail_screen.dart';

class ChatConversationsScreen extends StatefulWidget {
  final ChatService chatService;

  const ChatConversationsScreen({super.key, required this.chatService});

  @override
  State<ChatConversationsScreen> createState() => _ChatConversationsScreenState();
}

class _ChatConversationsScreenState extends State<ChatConversationsScreen> {
  List<Conversation> _conversations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
    _setupListeners();
  }

  void _setupListeners() {
    widget.chatService.onConversationUpdate.listen((conversation) {
      _loadConversations();
    });

    widget.chatService.onNewMessage.listen((message) {
      _loadConversations();
    });
  }

  Future<void> _loadConversations() async {
    setState(() => _isLoading = true);
    final conversations = await widget.chatService.getConversations();
    setState(() {
      _conversations = conversations;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFfcbd04)),
      );
    }

    if (_conversations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No conversations yet',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              'Start a new chat by tapping "New Chat"',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conversation = _conversations[index];
        return _buildConversationTile(conversation);
      },
    );
  }

  Widget _buildConversationTile(Conversation conversation) {
    return ListTile(
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFfcbd04), Color(0xFFd49903)],
          ),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.person, color: Color(0xFF15120b), size: 24),
        ),
      ),
      title: Text(
        conversation.otherUser.name,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        conversation.lastMessage,
        style: TextStyle(
          color: conversation.unreadCount > 0 ? const Color(0xFFfcbd04) : Colors.grey,
          fontWeight: conversation.unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _formatDate(conversation.lastMessageAt),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          if (conversation.unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFfcbd04),
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Text(
                '${conversation.unreadCount}',
                style: const TextStyle(
                  color: Color(0xFF15120b),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
      onTap: () {
        widget.chatService.markAsRead(conversation.otherUser.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(
              chatService: widget.chatService,
              otherUser: conversation.otherUser,
            ),
          ),
        ).then((_) => _loadConversations());
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (date.year == now.year) {
      return '${date.day}/${date.month}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}*/

import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/chat_service.dart';
import '../../models/chat_models.dart';
import 'chat_detail_screen.dart';

class ChatConversationsScreen extends StatefulWidget {
  final ChatService chatService;

  const ChatConversationsScreen({
    super.key,
    required this.chatService,
  });

  @override
  State<ChatConversationsScreen> createState() =>
      _ChatConversationsScreenState();
}

class _ChatConversationsScreenState
    extends State<ChatConversationsScreen> {
  List<Conversation> _conversations = [];
  bool _isLoading = true;

  StreamSubscription<List<Conversation>>? _conversationSubscription;

  @override
  void initState() {
    super.initState();

    print('🚀 ChatConversationsScreen initialized');

    _setupListeners();
    _loadConversations();
  }

  void _setupListeners() {
    _conversationSubscription =
        widget.chatService.onConversationUpdate.listen(
      (conversations) {
        print(
          '🔄 Conversation update received (${conversations.length} conversations)',
        );

        if (!mounted) return;

        setState(() {
          _conversations = conversations;
          _isLoading = false;
        });
      },
      onError: (error) {
        print('❌ Conversation stream error: $error');
      },
    );
  }

  Future<void> _loadConversations() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      print('📡 Loading conversations...');

      final conversations =
          await widget.chatService.getConversations();

      if (!mounted) return;

      print(
        '✅ Conversations loaded: ${conversations.length}',
      );

      setState(() {
        _conversations = conversations;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Failed to load conversations: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    print('🗑️ Disposing ChatConversationsScreen');

    _conversationSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFfcbd04),
        ),
      );
    }

    if (_conversations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No conversations yet',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Start a new chat by tapping "New Chat"',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        return _buildConversationTile(
          _conversations[index],
        );
      },
    );
  }

  Widget _buildConversationTile(
    Conversation conversation,
  ) {
    return ListTile(
      leading: Container(
        width: 50,
        height: 50,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFfcbd04),
              Color(0xFFd49903),
            ],
          ),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(
            Icons.person,
            color: Color(0xFF15120b),
            size: 24,
          ),
        ),
      ),
      title: Text(
        conversation.otherUser.name,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        conversation.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: conversation.unreadCount > 0
              ? const Color(0xFFfcbd04)
              : Colors.grey,
          fontWeight: conversation.unreadCount > 0
              ? FontWeight.w600
              : FontWeight.normal,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _formatDate(conversation.lastMessageAt),
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          if (conversation.unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFfcbd04),
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Text(
                '${conversation.unreadCount}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF15120b),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      onTap: () {
        widget.chatService
            .markAsRead(conversation.otherUser.id);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatDetailScreen(
              chatService: widget.chatService,
              otherUser: conversation.otherUser,
            ),
          ),
        ).then((_) {
          if (mounted) {
            _loadConversations();
          }
        });
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();

    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }

    if (date.year == now.year) {
      return '${date.day}/${date.month}';
    }

    return '${date.day}/${date.month}/${date.year}';
  }
}