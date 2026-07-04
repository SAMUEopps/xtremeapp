/*import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_models.dart';
import 'api_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;

  // Stream controllers for real-time updates
  final _messageController = StreamController<Message>.broadcast();
  final _conversationController = StreamController<Conversation>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<Message> get onNewMessage => _messageController.stream;
  Stream<Conversation> get onConversationUpdate => _conversationController.stream;
  Stream<Map<String, dynamic>> get onTyping => _typingController.stream;
  Stream<bool> get onConnectionChange => _connectionController.stream;

  bool get isConnected => _isConnected;

  Future<void> initialize(String token, String userId) async {
    _currentUserId = userId;
    
    // Initialize socket connection
    _socket = IO.io('https://www.xtremeluxurycollection.co.ke', <String, dynamic>{
      'path': '/api/socket/io',
      'transports': ['websocket', 'polling'],
      'autoConnect': false,
      'auth': {
        'token': token,
      },
    });

    _setupSocketListeners();
    _socket?.connect();
  }

  void _setupSocketListeners() {
    _socket?.onConnect((_) {
      print('Socket connected successfully');
      _isConnected = true;
      _connectionController.add(true);
    });

    _socket?.onConnectError((data) {
      print('Socket connection error: $data');
      _isConnected = false;
      _connectionController.add(false);
    });

    _socket?.onDisconnect((_) {
      print('Socket disconnected');
      _isConnected = false;
      _connectionController.add(false);
    });

    _socket?.on('new_message', (data) {
      print('New message received: $data');
      final message = Message.fromJson(data['message']);
      _messageController.add(message);
      
      // Update conversation list
      if (data['conversationId'] != null) {
        _fetchConversations();
      }
    });

    _socket?.on('message_sent', (data) {
      print('Message sent confirmation: $data');
      final message = Message.fromJson(data['message']);
      _messageController.add(message);
    });

    _socket?.on('user_typing', (data) {
      _typingController.add({
        'userId': data['userId'],
        'isTyping': data['isTyping'],
      });
    });

    _socket?.on('messages_read', (data) {
      print('Messages read by: ${data['by']}');
      _fetchConversations(); // Refresh to update unread counts
    });
  }

  void sendMessage(String receiverId, String content) {
    if (_socket != null && _isConnected) {
      _socket!.emit('send_message', {
        'receiverId': receiverId,
        'content': content,
      });
      print('Message sent to $receiverId: $content');
    } else {
      print('Cannot send message: Socket not connected');
    }
  }

  void markAsRead(String senderId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('mark_read', {'senderId': senderId});
    }
  }

  void startTyping(String receiverId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing_start', {'receiverId': receiverId});
    }
  }

  void stopTyping(String receiverId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing_end', {'receiverId': receiverId});
    }
  }

  Future<List<Conversation>> getConversations() async {
    try {
      final response = await ApiService.get('/api/chat/conversations');
      if (response['success'] == true || response['conversations'] != null) {
        final List<dynamic> conversationsJson = response['conversations'];
        return conversationsJson
            .map((json) => Conversation.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error fetching conversations: $e');
      return [];
    }
  }

  Future<List<Message>> getMessages(String userId) async {
    try {
      final response = await ApiService.get('/api/chat/messages?userId=$userId');
      if (response['messages'] != null) {
        final List<dynamic> messagesJson = response['messages'];
        return messagesJson.map((json) => Message.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching messages: $e');
      return [];
    }
  }

  Future<List<User>> getAvailableUsers() async {
    try {
      final response = await ApiService.get('/api/chat/users');
      if (response['users'] != null) {
        final List<dynamic> usersJson = response['users'];
        return usersJson
            .where((json) => json['_id'] != _currentUserId)
            .map((json) => User.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  Future<void> _fetchConversations() async {
    final conversations = await getConversations();
    for (var conv in conversations) {
      _conversationController.add(conv);
    }
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.close();
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _messageController.close();
    _conversationController.close();
    _typingController.close();
    _connectionController.close();
  }
}*/

/*import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/chat_models.dart';
import 'api_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;

  // Streams
  final _messageController = StreamController<Message>.broadcast();
  final _conversationController = StreamController<Conversation>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<Message> get onNewMessage => _messageController.stream;
  Stream<Conversation> get onConversationUpdate => _conversationController.stream;
  Stream<Map<String, dynamic>> get onTyping => _typingController.stream;
  Stream<bool> get onConnectionChange => _connectionController.stream;

  bool get isConnected => _isConnected;

  // ----------------------------
  // LOGGING HELPER
  // ----------------------------
  void _log(String message, [dynamic data]) {
    final timestamp = DateTime.now().toIso8601String();
    if (data != null) {
      print('🟢 [ChatService][$timestamp] $message => $data');
    } else {
      print('🟢 [ChatService][$timestamp] $message');
    }
  }

  void _logError(String message, [dynamic error]) {
    final timestamp = DateTime.now().toIso8601String();
    print('🔴 [ChatService][$timestamp] ERROR: $message');
    if (error != null) print('   ↳ $error');
  }

  // ----------------------------
  // INIT
  // ----------------------------
  Future<void> initialize(String token, String userId) async {
    _currentUserId = userId;

    _log('Initializing ChatService', {'userId': userId});

    _socket = IO.io(
      'https://www.xtremeluxurycollection.co.ke',
      <String, dynamic>{
        'path': '/api/socket/io',
        'transports': ['websocket', 'polling'],
        'autoConnect': false,
        'auth': {'token': token},
      },
    );

    _setupSocketListeners();

    _log('Connecting socket...');
    _socket?.connect();
  }

  // ----------------------------
  // SOCKET LISTENERS
  // ----------------------------
  void _setupSocketListeners() {
    _log('Setting up socket listeners');

    _socket?.onConnect((_) {
      _isConnected = true;
      _connectionController.add(true);
      _log('Socket connected ✅');
    });

    _socket?.onConnectError((data) {
      _isConnected = false;
      _connectionController.add(false);
      _logError('Socket connection error', data);
    });

    _socket?.onError((data) {
      _logError('Socket runtime error', data);
    });

    _socket?.onDisconnect((_) {
      _isConnected = false;
      _connectionController.add(false);
      _log('Socket disconnected ⚠️');
    });

    _socket?.on('new_message', (data) {
      _log('Incoming event: new_message', data);

      try {
        final message = Message.fromJson(data['message']);
        _messageController.add(message);

        if (data['conversationId'] != null) {
          _log('Refreshing conversations after new message');
          _fetchConversations();
        }
      } catch (e) {
        _logError('Failed to parse new_message', e);
      }
    });

    _socket?.on('message_sent', (data) {
      _log('Message sent confirmation', data);

      try {
        final message = Message.fromJson(data['message']);
        _messageController.add(message);
      } catch (e) {
        _logError('Failed to parse message_sent', e);
      }
    });

    _socket?.on('user_typing', (data) {
      _log('Typing event', data);

      _typingController.add({
        'userId': data['userId'],
        'isTyping': data['isTyping'],
      });
    });

    _socket?.on('messages_read', (data) {
      _log('Messages marked as read', data);
      _fetchConversations();
    });
  }

  // ----------------------------
  // SEND MESSAGE
  // ----------------------------
  void sendMessage(String receiverId, String content) {
    if (!_isConnected || _socket == null) {
      _logError('Cannot send message - socket not connected', {
        'receiverId': receiverId,
        'content': content,
      });
      return;
    }

    final payload = {
      'receiverId': receiverId,
      'content': content,
    };

    _socket!.emit('send_message', payload);

    _log('Outgoing event: send_message', payload);
  }

  // ----------------------------
  // TYPING
  // ----------------------------
  void startTyping(String receiverId) {
    if (!_isConnected) return;
    _socket?.emit('typing_start', {'receiverId': receiverId});
    _log('Typing started', {'receiverId': receiverId});
  }

  void stopTyping(String receiverId) {
    if (!_isConnected) return;
    _socket?.emit('typing_end', {'receiverId': receiverId});
    _log('Typing stopped', {'receiverId': receiverId});
  }

  // ----------------------------
  // READ RECEIPT
  // ----------------------------
  void markAsRead(String senderId) {
    if (!_isConnected) {
      _logError('Cannot mark as read - socket not connected');
      return;
    }

    _socket?.emit('mark_read', {'senderId': senderId});
    _log('Mark as read', {'senderId': senderId});
  }

  // ----------------------------
  // API CALLS
  // ----------------------------
  Future<List<Conversation>> getConversations() async {
    try {
      _log('Fetching conversations via API');

      final response = await ApiService.get('/api/chat/conversations');

      final list = response['conversations'] ?? [];

      return (list as List)
          .map((json) => Conversation.fromJson(json))
          .toList();
    } catch (e) {
      _logError('Failed to fetch conversations', e);
      return [];
    }
  }

  Future<List<Message>> getMessages(String userId) async {
    try {
      _log('Fetching messages', {'userId': userId});

      final response =
          await ApiService.get('/api/chat/messages?userId=$userId');

      final list = response['messages'] ?? [];

      return (list as List)
          .map((json) => Message.fromJson(json))
          .toList();
    } catch (e) {
      _logError('Failed to fetch messages', e);
      return [];
    }
  }

  Future<List<User>> getAvailableUsers() async {
    try {
      _log('Fetching available users');

      final response = await ApiService.get('/api/chat/users');

      final list = response['users'] ?? [];

      return (list as List)
          .where((json) => json['_id'] != _currentUserId)
          .map((json) => User.fromJson(json))
          .toList();
    } catch (e) {
      _logError('Failed to fetch users', e);
      return [];
    }
  }

  // ----------------------------
  // INTERNAL REFRESH
  // ----------------------------
  Future<void> _fetchConversations() async {
    final conversations = await getConversations();

    _log('Broadcasting ${conversations.length} conversations');

    for (var conv in conversations) {
      _conversationController.add(conv);
    }
  }

  // ----------------------------
  // CLEANUP
  // ----------------------------
  void disconnect() {
    _log('Disconnecting socket');

    _socket?.disconnect();
    _socket?.close();

    _isConnected = false;
  }

  void dispose() {
    _log('Disposing ChatService');

    disconnect();

    _messageController.close();
    _conversationController.close();
    _typingController.close();
    _connectionController.close();
  }
}*/

import 'dart:async';
import 'package:extreme_app/services/notification_service.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/chat_models.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  bool _isFetchingConversations = false;
  ChatService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;
  String? _sessionCookie;

  final _messageController = StreamController<Message>.broadcast();
  final _conversationController = StreamController<List<Conversation>>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<Message> get onNewMessage => _messageController.stream;
  Stream<List<Conversation>> get onConversationUpdate => _conversationController.stream;
  Stream<Map<String, dynamic>> get onTyping => _typingController.stream;
  Stream<bool> get onConnectionChange => _connectionController.stream;

  bool get isConnected => _isConnected;
  String? get currentUserId => _currentUserId;

  Future<void> initialize(String userId) async {
    if (_socket != null && _isConnected) {
      return;
    }

    _currentUserId = userId;
    
    // Get the session cookie/token
    _sessionCookie = await authService.getToken();
    
    print('🔵 Initializing ChatService');
    print('   UserId: $userId');
    print('   Session exists: ${_sessionCookie != null}');

    _socket = IO.io(
      'https://www.xtremeluxurycollection.co.ke',
      <String, dynamic>{
        'path': '/api/socket/io',
        'transports': ['websocket'],
        'autoConnect': false,
        'auth': {'token': _sessionCookie ?? ''},
        'extraHeaders': {
          'Cookie': 'auth-token=${_sessionCookie ?? ''}',
        },
      },
    );

    _setupSocketListeners();
    _socket?.connect();
  }

  void _setupSocketListeners() {
    _socket?.onConnect((_) {
      _isConnected = true;
      _connectionController.add(true);
      print('✅ Socket connected');
      _fetchConversations();
    });

    _socket?.onConnectError((data) {
      _isConnected = false;
      _connectionController.add(false);
      print('❌ Socket connection error: $data');
    });

    _socket?.onError((data) {
      print('❌ Socket error: $data');
    });

    _socket?.onDisconnect((_) {
      _isConnected = false;
      _connectionController.add(false);
      print('⚠️ Socket disconnected');
    });

    /*_socket?.on('new_message', (data) {
      print('📨 New message received: $data');
      try {
        final message = Message.fromJson(data['message']);
        _messageController.add(message);
        _fetchConversations();
      } catch (e) {
        print('❌ Failed to parse message: $e');
      }
    });*/

    _socket?.on('new_message', (data) {
    print('📨 New message received: $data');
    try {
      final message = Message.fromJson(data['message']);
      _messageController.add(message);
      _fetchConversations();
      
      // Show in-app notification for new message
      NotificationService().showInAppNotification(
        title: 'New Message from ${message.sender.name}',
        body: message.content,
        type: 'chat',
        data: {
          'senderId': message.sender.id,
          'senderName': message.sender.name,
          'messageId': message.id,
        },
      );
    } catch (e) {
      print('❌ Failed to parse message: $e');
    }
  });

    _socket?.on('message_sent', (data) {
      print('✅ Message sent confirmation: $data');
      try {
        final message = Message.fromJson(data['message']);
        _messageController.add(message);
        _fetchConversations();
      } catch (e) {
        print('❌ Failed to parse message_sent: $e');
      }
    });

    _socket?.on('user_typing', (data) {
      _typingController.add({
        'userId': data['userId'],
        'isTyping': data['isTyping'],
      });
    });

    _socket?.on('messages_read', (data) {
      print('📖 Messages marked as read');
      _fetchConversations();
    });
  }

  void sendMessage(String receiverId, String content) {
    if (!_isConnected || _socket == null) {
      print('❌ Cannot send message - socket not connected');
      return;
    }

    final payload = {
      'receiverId': receiverId,
      'content': content,
    };

    _socket!.emit('send_message', payload);
    print('📤 Message sent: $payload');
  }

  void startTyping(String receiverId) {
    if (!_isConnected) return;
    _socket?.emit('typing_start', {'receiverId': receiverId});
  }

  void stopTyping(String receiverId) {
    if (!_isConnected) return;
    _socket?.emit('typing_end', {'receiverId': receiverId});
  }

  void markAsRead(String senderId) {
    if (!_isConnected) return;
    _socket?.emit('mark_read', {'senderId': senderId});
    print('👁️ Marked messages from $senderId as read');
  }

  Future<List<Conversation>> getConversations() async {
    try {
      final response = await ApiService.get('/chat/conversations');
      final conversationsData = response['conversations'];
      
      if (conversationsData == null) return [];
      
      return (conversationsData as List)
          .map((json) => Conversation.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Failed to fetch conversations: $e');
      return [];
    }
  }

  Future<List<Message>> getMessages(String userId) async {
    try {
      final response = await ApiService.get('/chat/messages?userId=$userId');
      final messagesData = response['messages'];
      
      if (messagesData == null) return [];
      
      return (messagesData as List)
          .map((json) => Message.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Failed to fetch messages: $e');
      return [];
    }
  }

  Future<List<User>> getAvailableUsers() async {
    try {
      final response = await ApiService.get('/chat/users');
      final usersData = response['users'];
      
      if (usersData == null) return [];
      
      return (usersData as List)
          .where((json) => json['_id'] != _currentUserId)
          .map((json) => User.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Failed to fetch users: $e');
      return [];
    }
  }

  /*Future<void> _fetchConversations() async {
    final conversations = await getConversations();
    _conversationController.add(conversations);
  }*/

  Future<void> _fetchConversations() async {
  if (_isFetchingConversations) return;

  _isFetchingConversations = true;

  try {
    final conversations = await getConversations();

    if (!_conversationController.isClosed) {
      _conversationController.add(conversations);
    }
  } catch (e) {
    print('❌ Failed to update conversations: $e');
  } finally {
    _isFetchingConversations = false;
  }
}

  void disconnect() {
    _socket?.disconnect();
    _socket?.close();
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _messageController.close();
    _conversationController.close();
    _typingController.close();
    _connectionController.close();
  }
}