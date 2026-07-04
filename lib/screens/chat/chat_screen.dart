/*import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../models/chat_models.dart';
import 'chat_conversations_screen.dart';
import 'chat_users_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ChatService _chatService;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    final user = authService.currentUser;
    final token = await authService.getToken();
    
    if (user != null && token != null) {
      _chatService = ChatService();
      await _chatService.initialize(token, user.id);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15120b),
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF15120b),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFfcbd04),
          labelColor: const Color(0xFFfcbd04),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Conversations'),
            Tab(text: 'New Chat'),
          ],
        ),
      ),
      body: _isInitialized
          ? TabBarView(
              controller: _tabController,
              children: [
                ChatConversationsScreen(chatService: _chatService),
                ChatUsersScreen(chatService: _chatService),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFfcbd04),
              ),
            ),
    );
  }
}*/

import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import 'chat_conversations_screen.dart';
import 'chat_users_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ChatService get _chatService => ChatService();
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    try {
      final user = authService.currentUser;
      
      print('🔵 ChatScreen: Initializing');
      print('   User: ${user?.id} - ${user?.name}');
      
      if (user != null) {
        // Don't pass token, just user ID - the service will get the cookie
        await _chatService.initialize(user.id);
        
        if (mounted) {
          setState(() {
            _isInitialized = true;
            _errorMessage = null;
          });
        }
      } else {
        throw Exception('User not logged in');
      }
    } catch (e) {
      print('🔴 ChatScreen initialization error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isInitialized = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15120b),
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF15120b),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFfcbd04),
          labelColor: const Color(0xFFfcbd04),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Conversations'),
            Tab(text: 'New Chat'),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFfcbd04), size: 64),
            const SizedBox(height: 16),
            const Text(
              'Failed to load chats',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(_errorMessage!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isInitialized = false;
                });
                _initializeChat();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFfcbd04),
                foregroundColor: const Color(0xFF15120b),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (!_isInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFFfcbd04)),
            SizedBox(height: 16),
            Text('Connecting...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        ChatConversationsScreen(chatService: _chatService),
        ChatUsersScreen(chatService: _chatService),
      ],
    );
  }
}