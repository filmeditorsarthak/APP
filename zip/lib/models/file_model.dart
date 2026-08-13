import 'package:cloud_firestore/cloud_firestore.dart';

class FileModel {
  FileModel({
    required this.id,
    required this.name,
    required this.url,
    required this.size,
    required this.type,
    required this.uploadedAt,
  });

  final String id;
  final String name;
  final String url;
  final int size;
  final String type;
  final DateTime uploadedAt;

  factory FileModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return FileModel(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      url: (data['url'] ?? '').toString(),
      size: (data['size'] as num?)?.toInt() ?? 0,
      type: (data['type'] ?? '').toString(),
      uploadedAt: (data['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'url': url,
      'size': size,
      'type': type,
      'uploadedAt': FieldValue.serverTimestamp(),
    };
  }
}
