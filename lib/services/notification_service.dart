/*import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';


class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  bool _isInitialized = false;
  String? _fcmToken;
  
  // Stream for in-app notifications
  final StreamController<Map<String, dynamic>> _inAppNotificationController = 
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get onInAppNotification => _inAppNotificationController.stream;

  // Callback for navigation when notification is tapped
  Function(Map<String, dynamic>)? onNotificationTap;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Request permissions
      await _requestPermissions();
      
      // Initialize local notifications
      await _initializeLocalNotifications();
      
      // Get FCM token
      await _getFCMToken();
      
      // Setup handlers
      _setupForegroundMessageHandler();
      _setupBackgroundMessageHandler();
      _setupTokenRefreshHandler();
      
      _isInitialized = true;
      print('✅ Notification Service initialized');
      String? token = await FirebaseMessaging.instance.getToken();
      print("FCM TOKEN: $token");
    } catch (e) {
      print('❌ Notification Service initialization error: $e');
    }
  }

  /*Future<void> _requestPermissions() async {
    if (Platform.isIOS) {
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    
    // For Android 13+, notification permission is requested automatically
    print('✅ Notification permissions requested');
  }*/

  Future<void> _requestPermissions() async {
  final settings = await _firebaseMessaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  print('🔐 Authorization Status: ${settings.authorizationStatus}');
  print('✅ Notification permissions requested');
}

  Future<void> _initializeLocalNotifications() async {
    // Android settings
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    
    // iOS settings
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
    
    // Create notification channels for Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }
    
    print('✅ Local notifications initialized');
  }

  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel chatChannel = AndroidNotificationChannel(
      'chat_channel',
      'Chat Messages',
      description: 'Notifications for new chat messages',
      importance: Importance.high,
      showBadge: true,
      enableLights: true,
      enableVibration: true,
    );
    
    const AndroidNotificationChannel orderChannel = AndroidNotificationChannel(
      'order_channel',
      'Order Updates',
      description: 'Notifications for order status updates',
      importance: Importance.high,
      showBadge: true,
      enableLights: true,
      enableVibration: true,
    );
    
    const AndroidNotificationChannel generalChannel = AndroidNotificationChannel(
      'general_channel',
      'General Updates',
      description: 'General app notifications',
      importance: Importance.defaultImportance,
      showBadge: true,
      enableLights: true,
      enableVibration: true,
    );
    
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    await androidPlugin?.createNotificationChannel(chatChannel);
    await androidPlugin?.createNotificationChannel(orderChannel);
    await androidPlugin?.createNotificationChannel(generalChannel);
    
    print('✅ Notification channels created');
  }


  Future<void> _getFCMToken() async {
  try {
    print('==========================');
    print('🔔 STARTING FCM TOKEN FLOW');
    print('==========================');

    print('📱 FirebaseMessaging instance created');

    final notificationSettings =
        await FirebaseMessaging.instance.getNotificationSettings();

    print('🔐 Authorization Status: ${notificationSettings.authorizationStatus}');
    print('🔐 Alert: ${notificationSettings.alert}');
    print('🔐 Badge: ${notificationSettings.badge}');
    print('🔐 Sound: ${notificationSettings.sound}');

    print('📡 Requesting FCM token...');

    _fcmToken = await _firebaseMessaging.getToken();

    print('✅ TOKEN RECEIVED');
    print('📱 Token: $_fcmToken');
    print('📏 Length: ${_fcmToken?.length}');
  } catch (e, stack) {
    print('==========================');
    print('💥 FCM TOKEN FAILURE');
    print('==========================');
    print('ERROR: $e');
    print('STACK:');
    print(stack);
  }
}

  Future<void> _setupForegroundMessageHandler() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📨 Foreground message received: ${message.notification?.title}');
      
      // Show local notification
      _showLocalNotification(message);
      
      // Also send to in-app stream for custom UI
      _inAppNotificationController.add({
        'title': message.notification?.title ?? 'New Update',
        'body': message.notification?.body ?? '',
        'data': message.data,
        'type': message.data['type'] ?? 'general',
      });
    });
  }

  void _setupBackgroundMessageHandler() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    print('✅ Background message handler set up');
  }

  void _setupTokenRefreshHandler() {
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 FCM Token refreshed: $newToken');
      _fcmToken = newToken;
      _sendTokenToBackend(newToken);
    });
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    
    // Determine channel based on notification type
    String channelId = 'general_channel';
    if (message.data['type'] == 'chat') {
      channelId = 'chat_channel';
    } else if (message.data['type'] == 'order') {
      channelId = 'order_channel';
    }
    
    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == 'chat_channel' ? 'Chat Messages' : 
      channelId == 'order_channel' ? 'Order Updates' : 'General Updates',
      channelDescription: channelId == 'chat_channel' ? 'New chat messages' :
                         channelId == 'order_channel' ? 'Order status updates' : 'General notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: json.encode(message.data),
    );
  }

  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null) {
      final data = json.decode(response.payload!);
      print('🔔 Notification tapped: $data');
      
      if (onNotificationTap != null) {
        onNotificationTap!(data);
      }
    }
  }

  // Show custom in-app notification (for when app is open)
  Future<void> showInAppNotification({
    required String title,
    required String body,
    String type = 'general',
    Map<String, dynamic>? data,
  }) async {
    _inAppNotificationController.add({
      'title': title,
      'body': body,
      'type': type,
      'data': data ?? {},
    });
  }

  // Send FCM token to backend
  Future<void> sendTokenToBackend() async {
    if (_fcmToken == null) {
      await _getFCMToken();
    }
    
    if (_fcmToken != null) {
      await _sendTokenToBackend(_fcmToken!);
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
  try {
    print('==========================');
    print('🚀 SENDING TOKEN TO BACKEND');
    print('==========================');

    print('🎫 Token Length: ${token.length}');

    final authToken = await authService.getToken();

    print('🔑 Auth token exists: ${authToken != null}');

    if (authToken == null) {
      print('❌ No auth token found');
      return;
    }

    final url = Uri.parse(
      'https://www.xtremeluxurycollection.co.ke/api/notifications/register-token',
    );

    print('🌐 URL: $url');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Cookie': 'auth-token=$authToken',
      },
      body: json.encode({
        'fcmToken': token,
      }),
    );

    print('📥 STATUS: ${response.statusCode}');
    print('📥 BODY: ${response.body}');

    if (response.statusCode == 200) {
      print('✅ Token registered successfully');
    } else {
      print('❌ Registration failed');
    }
  } catch (e, stack) {
    print('💥 BACKEND TOKEN ERROR');
    print(e);
    print(stack);
  }
}

  // Delete FCM token on logout
  Future<void> deleteTokenFromBackend() async {
    if (_fcmToken == null) return;
    
    try {
      final authToken = await authService.getToken();
      if (authToken == null) return;
      
      final response = await http.delete(
        Uri.parse('https://www.xtremeluxurycollection.co.ke/api/notifications/register-token'),
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'auth-token=$authToken',
        },
        body: json.encode({'fcmToken': _fcmToken}),
      );
      
      if (response.statusCode == 200) {
        print('✅ FCM token deleted from backend');
      } else {
        print('⚠️ Failed to delete FCM token: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting FCM token: $e');
    }
  }

  void dispose() {
    _inAppNotificationController.close();
  }
}

// Top-level function for background handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📬 Background message received: ${message.notification?.title}');
  // You can add background processing here
}*/

/*import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class NotificationService {
  static final NotificationService _instance =
      NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _token;

  final StreamController<Map<String, dynamic>> _stream =
      StreamController.broadcast();

  
   Stream<Map<String, dynamic>> get onInAppNotification => _stream.stream;    

  Stream<Map<String, dynamic>> get inAppStream => _stream.stream;

  Function(Map<String, dynamic>)? onTap;

  // ---------------- INIT ----------------

  Future<void> initialize() async {
    if (_initialized) {
      print("⚠️ NotificationService already initialized");
      return;
    }

    try {
      print("🚀 INIT NOTIFICATION SERVICE");

      await _requestPermissions();
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      await _initLocalNotifications();

      await _initFCMToken();

      _setupHandlers();

      _initialized = true;

      print("✅ NotificationService READY");
    } catch (e, st) {
      print("❌ INIT FAILED: $e");
      print(st);
    }
  }

  // ---------------- PERMISSIONS ----------------

  Future<void> _requestPermissions() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("🔐 Permission: ${settings.authorizationStatus}");
  }

  // ---------------- LOCAL NOTIFICATIONS ----------------

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const ios = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: android,
      iOS: ios,
    );

    await _local.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onTap,
    );

    if (Platform.isAndroid) {
      final androidPlugin = _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(
        /* AndroidNotificationChannel(
          'general',
          'General Notifications',
          importance: Importance.high,
        ),*/
        const AndroidNotificationChannel(
          'chat_messages',
          'Chat Messages',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        )
      );
    }

    print("📦 Local notifications ready");
  }

  // ---------------- TOKEN ----------------

  Future<void> _initFCMToken() async {
    try {
      print("📡 Fetching FCM token...");

      final token = await _fcm.getToken();

      if (token == null) {
        print("❌ FCM token is NULL");
        return;
      }

      _token = token;

      print("🎯 FCM TOKEN RECEIVED");
      print("🔑 ${token.substring(0, 20)}...");
      print("📏 Length: ${token.length}");
    } catch (e, st) {
      print("💥 TOKEN ERROR: $e");
      print(st);
    }
  }

  // ---------------- HANDLERS ----------------

  void _setupHandlers() {
    FirebaseMessaging.onMessage.listen((message) {
      print("📩 FOREGROUND MESSAGE");

      _showLocal(message);

      _stream.add({
        "title": message.notification?.title ?? "No title",
        "body": message.notification?.body ?? "",
        "type": message.data['type'] ?? 'general',
        "data": message.data,
      });
    });

    FirebaseMessaging.onBackgroundMessage(_bgHandler);

    _fcm.onTokenRefresh.listen((newToken) {
      print("🔄 TOKEN REFRESHED");
      _token = newToken;
      _sendToBackend(newToken);
    });

    print("🧠 Handlers attached");
  }

  // ================================
// IN-APP NOTIFICATION API
// ================================
Future<void> showInAppNotification({
  required String title,
  required String body,
  String type = 'general',
  Map<String, dynamic>? data,
}) async {
  try {
    print('🟡 IN-APP NOTIFICATION');
    print('   Title: $title');
    print('   Body: $body');
    print('   Type: $type');

    _stream.add({
      'title': title,
      'body': body,
      'type': type,
      'data': data ?? {},
      'timestamp': DateTime.now().toIso8601String(),
    });
  } catch (e) {
    print('❌ In-app notification error: $e');
  }
}

  // ---------------- LOCAL DISPLAY ----------------

  Future<void> _showLocal(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _local.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title ?? 'No title',
      body: notification.body ?? '',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'chat_messages',
          'Chat Messages',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          fullScreenIntent: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );;

  }

  void _onTap(NotificationResponse response) {
    if (response.payload == null) return;

    final data = jsonDecode(response.payload!);

    print("👆 Notification tapped: $data");

    if (onTap != null) onTap!(data);
  }

  // ---------------- BACKEND ----------------

  Future<void> sendTokenToBackend() async {
    if (_token == null) await _initFCMToken();
    if (_token != null) await _sendToBackend(_token!);
  }

  Future<void> _sendToBackend(String token) async {
    try {
      print("📤 Sending token to backend...");

      final auth = await authService.getToken();

      if (auth == null) {
        print("❌ No auth token");
        return;
      }

      final url = Uri.parse(
        "https://www.xtremeluxurycollection.co.ke/api/notifications/register-token",
      );

      final res = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Cookie": "auth-token=$auth",
        },
        body: jsonEncode({"fcmToken": token}),
      );

      print("📥 STATUS: ${res.statusCode}");
      print("📥 BODY: ${res.body}");
    } catch (e, st) {
      print("💥 BACKEND ERROR: $e");
      print(st);
    }
  }

  Future<void> deleteTokenFromBackend() async {
    if (_token == null) return;

    try {
      final auth = await authService.getToken();
      if (auth == null) return;

      await http.delete(
        Uri.parse(
          "https://www.xtremeluxurycollection.co.ke/api/notifications/register-token",
        ),
        headers: {
          "Content-Type": "application/json",
          "Cookie": "auth-token=$auth",
        },
        body: jsonEncode({"fcmToken": _token}),
      );

      print("🗑️ Token deleted from backend");
    } catch (e) {
      print("❌ Delete token error: $e");
    }
  }

  void dispose() {
    _stream.close();
  }
}

// BACKGROUND HANDLER
@pragma('vm:entry-point')
Future<void> _bgHandler(RemoteMessage message) async {
  print("📬 BG MESSAGE: ${message.notification?.title}");
}*/

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:extreme_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class NotificationService {
  static final NotificationService _instance =
      NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _token;

  final StreamController<Map<String, dynamic>> _stream =
      StreamController.broadcast();

  Stream<Map<String, dynamic>> get onInAppNotification => _stream.stream;

  Function(Map<String, dynamic>)? onTap;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      print("🚀 INIT NOTIFICATION SERVICE");

      await _requestPermissions();
      await _initLocalNotifications();
      await _initFCMToken();
      _setupHandlers();

      _initialized = true;
      print("✅ NotificationService READY");
    } catch (e) {
      print("❌ INIT FAILED: $e");
    }
  }

  // ---------------- PERMISSIONS ----------------
  Future<void> _requestPermissions() async {
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // ---------------- LOCAL NOTIFICATIONS ----------------
  Future<void> _initLocalNotifications() async {
    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      'chat_messages',
      'Chat Messages',
      description: 'Notifications for chat messages',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
      sound: RawResourceAndroidNotificationSound('notification'),
    );

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _local.initialize(
      settings: settings, // ✅ FIXED (named parameter)
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    if (Platform.isAndroid) {
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  // ---------------- FCM TOKEN ----------------
  Future<void> _initFCMToken() async {
    try {
      _token = await _fcm.getToken();

      if (_token != null) {
        print("✅ FCM Token: ${_token!.substring(0, 20)}...");
        await sendTokenToBackend();
      }

      _fcm.onTokenRefresh.listen((newToken) {
        _token = newToken;
        sendTokenToBackend();
      });
    } catch (e) {
      print("❌ Token error: $e");
    }
  }

  // ---------------- HANDLERS ----------------
  void _setupHandlers() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("📩 Foreground message");
      _showLocalNotification(message);
      _addToStream(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("📱 Notification opened");
      _handleNotificationTap(message.data);
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        print("📱 App opened from terminated state");
        _handleNotificationTap(message.data);
      }
    });
  }

  // ---------------- SHOW NOTIFICATION ----------------
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'chat_messages',
      'Chat Messages',
      channelDescription: 'Chat message notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('notification'),
      enableVibration: true,
    );

    final DarwinNotificationDetails iosDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _local.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title ?? 'No title',
      body: notification.body ?? '',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'chat_messages',
          'Chat Messages',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('notification'),
          enableVibration: true,
          fullScreenIntent: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );;
  }

  // ---------------- STREAM ----------------
  void _addToStream(RemoteMessage message) {
    _stream.add({
      'title': message.notification?.title ?? 'New Message',
      'body': message.notification?.body ?? '',
      'type': message.data['type'] ?? 'chat',
      'data': message.data,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ---------------- TAP HANDLING ----------------
  void _onNotificationTap(NotificationResponse response) {
    if (response.payload == null) return;

    try {
      final data = jsonDecode(response.payload!);
      _handleNotificationTap(data);
    } catch (e) {
      print("❌ Payload error: $e");
    }
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    print("🔔 Notification tapped: $data");

    if (data['type'] == 'chat') {
      if (onTap != null) onTap!(data);
    }
  }

  // ---------------- SEND TOKEN ----------------
  Future<void> sendTokenToBackend() async {
    if (_token == null) return;

    try {
      final auth = await authService.getToken();
      if (auth == null) return;

      final url = Uri.parse(
        "https://www.xtremeluxurycollection.co.ke/api/notifications/register-token",
      );

      final res = await http.post(
        url,
        /* headers: {
          "Content-Type": "application/json",
          "Cookie": "auth-token=$auth",
        },*/
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $auth",
        },
        body: jsonEncode({"fcmToken": _token}),
      );

      print("✅ Token sent: ${res.statusCode}");
    } catch (e) {
      print("❌ Backend error: $e");
    }
  }

  // ---------------- DISPOSE ----------------
  void dispose() {
    _stream.close();
  }
    // ================================
// IN-APP NOTIFICATION API
// ================================
Future<void> showInAppNotification({
  required String title,
  required String body,
  String type = 'general',
  Map<String, dynamic>? data,
}) async {
  try {
    print('🟡 IN-APP NOTIFICATION');
    print('   Title: $title');
    print('   Body: $body');
    print('   Type: $type');

    _stream.add({
      'title': title,
      'body': body,
      'type': type,
      'data': data ?? {},
      'timestamp': DateTime.now().toIso8601String(),
    });
  } catch (e) {
    print('❌ In-app notification error: $e');
  }
}

  Future<void> deleteTokenFromBackend() async {
    if (_token == null) return;

    try {
      final auth = await authService.getToken();
      if (auth == null) return;

      await http.delete(
        Uri.parse(
          "https://www.xtremeluxurycollection.co.ke/api/notifications/register-token",
        ),
        headers: {
          "Content-Type": "application/json",
          "Cookie": "auth-token=$auth",
        },
        body: jsonEncode({"fcmToken": _token}),
      );

      print("🗑️ Token deleted from backend");
    } catch (e) {
      print("❌ Delete token error: $e");
    }
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

  print("BACKGROUND MESSAGE");
}