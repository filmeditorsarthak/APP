import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String senderId;
  final String senderRole;
  final String text;
  final DateTime sentAt;

  factory MessageModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return MessageModel(
      id: doc.id,
      senderId: (data['senderId'] ?? '').toString(),
      senderRole: (data['senderRole'] ?? '').toString(),
      text: (data['text'] ?? '').toString(),
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderRole': senderRole,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
    };
  }
}
