import 'package:cinexa/models/notification_model.dart';
import 'package:cinexa/providers/auth_provider.dart';
import 'package:cinexa/services/notification_service.dart';
import 'package:cinexa/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: _notificationService.getNotifications(user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load notifications.'));
          }

          final notifications = snapshot.data ?? const <NotificationModel>[];
          if (notifications.isEmpty) {
            return const Center(child: Text('No notifications yet.'));
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final item = notifications[index];
              final unread = !item.read;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: unread ? AppColors.accent : AppColors.card,
                  child: Icon(
                    unread ? Icons.notifications_active : Icons.notifications_none,
                    color: AppColors.textPrimary,
                  ),
                ),
                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(item.body),
                trailing: Text(
                  DateFormat('MMM d').format(item.createdAt),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                onTap: () async {
                  if (unread) {
                    await _notificationService.markNotificationAsRead(user.id, item.id);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
