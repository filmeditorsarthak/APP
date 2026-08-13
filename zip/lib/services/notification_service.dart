import 'package:cinexa/models/notification_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  NotificationService({
    FirebaseFirestore? firestore,
    FirebaseMessaging? messaging,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _messaging = messaging ?? FirebaseMessaging.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;
  final FirebaseAuth _auth;

  Future<void> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await saveToken();
    }
  }

  Future<void> saveToken() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final token = await _messaging.getToken();
    if (token == null || token.isEmpty) return;

    await _firestore.collection('users').doc(uid).update({
      'fcmToken': token,
    });
  }

  Future<void> writeNotification({
    required String uid,
    required String type,
    required String title,
    required String body,
  }) async {
    await _firestore.collection('users').doc(uid).collection('notifications').add({
      'type': type,
      'title': title,
      'body': body,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<NotificationModel>> getNotifications(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(NotificationModel.fromFirestore).toList());
  }

  Future<void> markNotificationAsRead(String uid, String notificationId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'read': true});
  }

  // TODO: Actual FCM push delivery via Cloud Functions belongs in a separate backend deployment.
  Future<void> handleForegroundMessage() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;
      final title = message.notification?.title ?? 'New update';
      final body = message.notification?.body ?? 'You have a new update.';
      writeNotification(uid: uid, type: 'fcm', title: title, body: body);
    });
  }

  Future<void> handleOpenMessage() async {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;
      final title = message.notification?.title ?? 'New update';
      final body = message.notification?.body ?? 'You have a new update.';
      writeNotification(uid: uid, type: 'fcm', title: title, body: body);
    });
  }
}
