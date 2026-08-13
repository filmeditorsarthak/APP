import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.paymentEnabled,
    required this.createdAt,
    this.photoUrl,
    this.fcmToken,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool paymentEnabled;
  final DateTime createdAt;
  final String? photoUrl;
  final String? fcmToken;

  bool get isAdmin => role == 'admin';

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      role: (data['role'] ?? 'client').toString(),
      paymentEnabled: data['paymentEnabled'] == true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      photoUrl: data['photoUrl'] as String?,
      fcmToken: data['fcmToken'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'paymentEnabled': paymentEnabled,
      'createdAt': FieldValue.serverTimestamp(),
      'photoUrl': photoUrl,
      'fcmToken': fcmToken,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    bool? paymentEnabled,
    DateTime? createdAt,
    String? photoUrl,
    String? fcmToken,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      paymentEnabled: paymentEnabled ?? this.paymentEnabled,
      createdAt: createdAt ?? this.createdAt,
      photoUrl: photoUrl ?? this.photoUrl,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
