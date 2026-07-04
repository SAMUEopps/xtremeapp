import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class InAppNotificationWidget extends StatefulWidget {
  final Widget child;
  
  const InAppNotificationWidget({super.key, required this.child});

  @override
  State<InAppNotificationWidget> createState() => _InAppNotificationWidgetState();
}

class _InAppNotificationWidgetState extends State<InAppNotificationWidget> {
  StreamSubscription<Map<String, dynamic>>? _notificationSubscription;
  Map<String, dynamic>? _currentNotification;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _setupNotificationListener();
  }

  void _setupNotificationListener() {
    _notificationSubscription = NotificationService().onInAppNotification.listen((notification) {
      setState(() {
        _currentNotification = notification;
      });
      
      // Auto-hide after 4 seconds
      _hideTimer?.cancel();
      _hideTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) {
          setState(() {
            _currentNotification = null;
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
     if (_currentNotification != null)
      Positioned(
        top: MediaQuery.of(context).padding.top + 10,
        left: 16,
        right: 16,
        child: _buildAnimatedBanner(),
      ),
      ],
    );
  }

  Color _getNotificationColor() {
    final type = _currentNotification?['type'] ?? 'general';
    switch (type) {
      case 'chat':
        return const Color(0xFFfcbd04);
      case 'order':
        return Colors.green;
      default:
        return const Color(0xFF15120b);
    }
  }

  Widget _getNotificationIcon() {
    final type = _currentNotification?['type'] ?? 'general';
    switch (type) {
      case 'chat':
        return const Icon(Icons.chat_bubble, color: Colors.white);
      case 'order':
        return const Icon(Icons.shopping_bag, color: Colors.white);
      default:
        return const Icon(Icons.notifications, color: Colors.white);
    }
  }

  Widget _buildAnimatedBanner() {
  return Material(
    color: Colors.transparent,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _getNotificationColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
          )
        ],
      ),
      child: Row(
        children: [
          _getNotificationIcon(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currentNotification!['title'] ?? 'Notification',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentNotification!['body'] ?? '',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() => _currentNotification = null);
            },
            child: const Icon(Icons.close, color: Colors.white70),
          )
        ],
      ),
    ),
  );
}
}

