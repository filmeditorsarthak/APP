import 'package:cinexa/models/message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  ChatService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> sendMessage({
    required String projectId,
    required String senderId,
    required String senderRole,
    required String text,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      return;
    }

    final payload = {
      'senderId': senderId,
      'senderRole': senderRole,
      'text': trimmedText,
      'sentAt': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('projects')
        .doc(projectId)
        .collection('messages')
        .add(payload);
  }

  Stream<List<MessageModel>> getMessages(String projectId) {
    return _firestore
        .collection('projects')
        .doc(projectId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(MessageModel.fromFirestore).toList());
  }
}
